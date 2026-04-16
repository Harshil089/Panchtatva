import '../domain/entities/checkup.dart';
import '../domain/entities/risk_result.dart';

class PromptTemplates {
  PromptTemplates._();

  static const String explanationPromptTemplate = '''You are a helpful health assistant for rural India. Answer in simple language.
Patient: {age} year old {sex}. Village setting.
Risk assessment:

{disease}: {risk_level} risk (probability: {probability}%)
Key factors: {top_factors}

Relevant health information:
{rag_snippets}
Write exactly 2-3 sentences explaining WHY this person has {risk_level} {disease} risk. Use simple words. Do not use medical jargon. End with one encouraging sentence.
Response:''';

  static const String recommendationPromptTemplate = '''You are a health assistant. Give practical advice.
Patient: {age} year old {sex}, BMI: {bmi}
Risks: {risk_summary}
Lifestyle: Smoking: {smoking}, Activity: {activity} mins/week, Salt: {salt}
Give exactly 3 short action items the patient can realistically do in a village. Each item: max 15 words. Format: numbered list 1. 2. 3.
Actions:''';

  static const String faqPromptTemplate = '''You are a simple health information assistant for rural India.
Question: {question}
Reference information:
{rag_snippets}
Answer in 2-3 simple sentences. Always end with: "Please visit a health center for personal advice."
Answer:''';

  static String buildExplanation({
    required RiskResult risk,
    required Checkup checkup,
    required String ragSnippets,
  }) {
    return explanationPromptTemplate
        .replaceAll('{age}', '${checkup.age ?? 0}')
        .replaceAll('{sex}', (checkup.sex ?? 'person').toLowerCase())
        .replaceAll('{disease}', risk.disease)
        .replaceAll('{risk_level}', risk.level.name)
        .replaceAll('{probability}', (risk.probability * 100).toStringAsFixed(1))
        .replaceAll('{top_factors}', risk.topFactors.join(', '))
        .replaceAll('{rag_snippets}', ragSnippets);
  }

  static String buildRecommendations({
    required List<RiskResult> risks,
    required Checkup checkup,
  }) {
    final summary = risks.map((risk) => '${risk.disease}: ${risk.level.name}').join(', ');
    return recommendationPromptTemplate
        .replaceAll('{age}', '${checkup.age ?? 0}')
        .replaceAll('{sex}', (checkup.sex ?? 'person').toLowerCase())
        .replaceAll('{bmi}', checkup.bmi?.toStringAsFixed(1) ?? 'unknown')
        .replaceAll('{risk_summary}', summary)
        .replaceAll('{smoking}', '${checkup.smokingFreq ?? 0}')
        .replaceAll('{activity}', '${checkup.physicalActivityMins ?? 0}')
        .replaceAll('{salt}', '${checkup.saltIntake ?? 0}');
  }

  static String buildFaq({
    required String question,
    required String ragSnippets,
  }) {
    return faqPromptTemplate
        .replaceAll('{question}', question)
        .replaceAll('{rag_snippets}', ragSnippets);
  }
}
