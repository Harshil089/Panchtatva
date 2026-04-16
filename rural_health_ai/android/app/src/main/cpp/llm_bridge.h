#pragma once

#include <jni.h>

#ifdef __cplusplus
extern "C" {
#endif

jlong Java_com_ruralhealth_ai_LlmEngine_nativeInit(JNIEnv*, jobject, jstring modelPath, jint nCtx, jint nThreads);
void Java_com_ruralhealth_ai_LlmEngine_nativeFree(JNIEnv*, jobject, jlong handle);
jstring Java_com_ruralhealth_ai_LlmEngine_nativeGenerate(JNIEnv*, jobject, jlong handle, jstring prompt, jint maxTokens, jfloat temperature);
jboolean Java_com_ruralhealth_ai_LlmEngine_nativeIsReady(JNIEnv*, jobject, jlong handle);

#ifdef __cplusplus
}
#endif
