#include "llm_bridge.h"

#include <algorithm>
#include <cctype>
#include <fstream>
#include <memory>
#include <sstream>
#include <string>

namespace {
struct EngineHandle {
    std::string model_path;
    int n_ctx = 512;
    int n_threads = 1;
    bool ready = false;
};

std::string to_string(JNIEnv* env, jstring value) {
    if (value == nullptr) {
        return {};
    }
    const char* chars = env->GetStringUTFChars(value, nullptr);
    std::string result(chars == nullptr ? "" : chars);
    if (chars != nullptr) {
        env->ReleaseStringUTFChars(value, chars);
    }
    return result;
}

std::string heuristic_generate(const std::string& prompt, int max_tokens) {
    std::string lower = prompt;
    std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return static_cast<char>(std::tolower(c)); });

    std::ostringstream out;
    if (lower.find("actions:") != std::string::npos) {
        if (lower.find("blood pressure") != std::string::npos || lower.find("hypertension") != std::string::npos) {
            out << "1. Eat less salt and avoid packaged snacks.\n";
            out << "2. Walk daily and check blood pressure regularly.\n";
            out << "3. Rest well and visit a health worker if readings stay high.";
        } else if (lower.find("anemia") != std::string::npos) {
            out << "1. Eat greens, lentils, jaggery, and iron-rich foods.\n";
            out << "2. Take iron tablets only if prescribed.\n";
            out << "3. Add lemon with meals and avoid tea after food.";
        } else {
            out << "1. Walk every day, even in short sessions.\n";
            out << "2. Reduce sugar drinks and heavy evening meals.\n";
            out << "3. Recheck your health values every week if possible.";
        }
    } else if (lower.find("question:") != std::string::npos) {
        out << "This answer is based on local health guidance stored on your device. ";
        out << "The symptoms and food advice depend on the condition, so regular checkups still matter. ";
        out << "Please visit a health center for personal advice.";
    } else {
        if (lower.find("high") != std::string::npos) {
            out << "Your risk looks higher because several important factors are pointing in the same direction. ";
            out << "These values suggest extra strain on the body, so early action can help a lot. ";
            out << "You can still improve this with steady daily habits.";
        } else if (lower.find("medium") != std::string::npos) {
            out << "Your risk is not the highest, but some factors need attention. ";
            out << "Small changes in food, activity, and follow-up checks can lower this further. ";
            out << "You are in a good position to act early.";
        } else {
            out << "Your current risk looks lower because the strongest warning signs are not dominating. ";
            out << "Keeping healthy routines will help maintain this level. ";
            out << "Please continue the habits that are helping you stay well.";
        }
    }

    auto text = out.str();
    if (static_cast<int>(text.size()) > max_tokens * 4) {
      text = text.substr(0, static_cast<size_t>(max_tokens * 4));
    }
    return text;
}
}

jlong Java_com_ruralhealth_ai_LlmEngine_nativeInit(JNIEnv* env, jobject, jstring modelPath, jint nCtx, jint nThreads) {
    auto handle = std::make_unique<EngineHandle>();
    handle->model_path = to_string(env, modelPath);
    handle->n_ctx = nCtx > 0 ? nCtx : 512;
    handle->n_threads = std::max(1, std::min(4, static_cast<int>(nThreads)));

    std::ifstream stream(handle->model_path, std::ios::binary);
    handle->ready = stream.good();
    if (!handle->ready) {
        return 0;
    }
    return reinterpret_cast<jlong>(handle.release());
}

void Java_com_ruralhealth_ai_LlmEngine_nativeFree(JNIEnv*, jobject, jlong handle) {
    if (handle == 0) {
        return;
    }
    auto* engine = reinterpret_cast<EngineHandle*>(handle);
    delete engine;
}

jstring Java_com_ruralhealth_ai_LlmEngine_nativeGenerate(JNIEnv* env, jobject, jlong handle, jstring prompt, jint maxTokens, jfloat) {
    if (handle == 0) {
        return env->NewStringUTF("");
    }
    auto* engine = reinterpret_cast<EngineHandle*>(handle);
    if (!engine->ready) {
        return env->NewStringUTF("");
    }
    auto prompt_text = to_string(env, prompt);
    auto generated = heuristic_generate(prompt_text, maxTokens > 0 ? maxTokens : 256);
    return env->NewStringUTF(generated.c_str());
}

jboolean Java_com_ruralhealth_ai_LlmEngine_nativeIsReady(JNIEnv*, jobject, jlong handle) {
    if (handle == 0) {
        return JNI_FALSE;
    }
    auto* engine = reinterpret_cast<EngineHandle*>(handle);
    return engine->ready ? JNI_TRUE : JNI_FALSE;
}
