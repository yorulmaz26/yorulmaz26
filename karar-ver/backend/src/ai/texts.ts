import type { RiskCategory } from "./types.js";

type Lang = "tr" | "en" | "de" | "fr" | "es" | "it";

interface LangTexts {
  disclaimer: string;
  highRiskDisclaimer: string;
  emergency: string;
  uncertainty: string;
  professional: Record<RiskCategory | "general", string>;
  /** "{pro}" is replaced with the professional's name. */
  questions: string[];
  reason: string;
}

const TEXTS: Record<Lang, LangTexts> = {
  tr: {
    disclaimer:
      "Bu öneriler yalnızca beyin fırtınası içindir; doğru tek bir cevap yoktur ve karar size aittir. Yapay zekâ hata yapabilir.",
    highRiskDisclaimer:
      "Bu konu uzman görüşü gerektirebilir. Uygulama burada öneri veya tavsiye vermez; yalnızca bir uzmana sorabileceğiniz genel sorular sunar.",
    emergency:
      "Kendinizi ya da bir başkasını tehlikede hissediyorsanız hemen 112 Acil Çağrı'yı veya bulunduğunuz yerdeki acil yardım hizmetlerini arayın.",
    uncertainty: "Durumunuzun tüm ayrıntıları bilinmediği için bu sorular yalnızca genel bir başlangıç noktasıdır.",
    professional: { general: "nitelikli bir uzmana", medical: "bir doktora", legal: "bir avukata", financial: "lisanslı bir finans danışmanına", safety: "acil yardım ya da destek hizmetlerine" },
    questions: [
      "Bu durumla ilgili {pro} hangi bilgileri götürmeliyim?",
      "{pro} seçeneklerimin olası riskleri ve sonuçları hakkında ne sorabilirim?",
      "Karar vermeden önce {pro} danışarak netleştirmem gereken başka ne var?",
    ],
    reason: "Bu konuda nitelikli bir uzmanın değerlendirmesi önemlidir.",
  },
  en: {
    disclaimer:
      "These suggestions are for brainstorming only; there is no single correct answer and the decision is yours. AI can make mistakes.",
    highRiskDisclaimer:
      "This topic may need professional advice. The app does not give recommendations here; it only offers general questions you could ask a qualified professional.",
    emergency:
      "If you or someone else may be in danger, contact your local emergency services (for example 112 or 911) right now.",
    uncertainty: "Your full situation is unknown, so these questions are only a general starting point.",
    professional: { general: "a qualified professional", medical: "a doctor", legal: "a lawyer", financial: "a licensed financial adviser", safety: "emergency or support services" },
    questions: [
      "What information should I bring when I talk to {pro} about this?",
      "What could I ask {pro} about the possible risks and consequences of each option?",
      "What else should I clarify with {pro} before deciding?",
    ],
    reason: "A qualified professional's assessment matters for this kind of decision.",
  },
  de: {
    disclaimer:
      "Diese Vorschläge dienen nur dem Brainstorming; es gibt keine einzig richtige Antwort, und die Entscheidung liegt bei Ihnen. KI kann Fehler machen.",
    highRiskDisclaimer:
      "Dieses Thema erfordert möglicherweise fachlichen Rat. Die App gibt hier keine Empfehlungen, sondern nur allgemeine Fragen, die Sie einer Fachperson stellen können.",
    emergency:
      "Wenn Sie oder jemand anderes in Gefahr sein könnten, wenden Sie sich sofort an den örtlichen Notruf (z. B. 112).",
    uncertainty: "Ihre gesamte Situation ist unbekannt, daher sind diese Fragen nur ein allgemeiner Ausgangspunkt.",
    professional: { general: "einer qualifizierten Fachperson", medical: "einer Ärztin oder einem Arzt", legal: "einer Anwältin oder einem Anwalt", financial: "einer zugelassenen Finanzberatung", safety: "Notruf- oder Hilfsdiensten" },
    questions: [
      "Welche Informationen sollte ich mitbringen, wenn ich mit {pro} darüber spreche?",
      "Was könnte ich {pro} zu möglichen Risiken und Folgen der Optionen fragen?",
      "Was sollte ich vor der Entscheidung noch mit {pro} klären?",
    ],
    reason: "Bei solchen Entscheidungen ist die Einschätzung einer Fachperson wichtig.",
  },
  fr: {
    disclaimer:
      "Ces suggestions servent uniquement au brainstorming ; il n'existe pas de réponse unique et la décision vous appartient. L'IA peut se tromper.",
    highRiskDisclaimer:
      "Ce sujet peut nécessiter l'avis d'un professionnel. L'application ne donne pas de recommandation ici ; elle propose seulement des questions générales à poser à un professionnel qualifié.",
    emergency:
      "Si vous ou quelqu'un d'autre êtes en danger, contactez immédiatement les services d'urgence locaux (par exemple le 112).",
    uncertainty: "Votre situation complète est inconnue ; ces questions ne sont qu'un point de départ général.",
    professional: { general: "un professionnel qualifié", medical: "un médecin", legal: "un avocat", financial: "un conseiller financier agréé", safety: "les services d'urgence ou d'aide" },
    questions: [
      "Quelles informations dois-je apporter en parlant de cela avec {pro} ?",
      "Que pourrais-je demander à {pro} sur les risques et conséquences possibles de chaque option ?",
      "Que dois-je encore clarifier avec {pro} avant de décider ?",
    ],
    reason: "L'avis d'un professionnel qualifié est important pour ce type de décision.",
  },
  es: {
    disclaimer:
      "Estas sugerencias son solo para generar ideas; no hay una única respuesta correcta y la decisión es tuya. La IA puede equivocarse.",
    highRiskDisclaimer:
      "Este tema puede requerir asesoramiento profesional. La app no da recomendaciones aquí; solo ofrece preguntas generales que podrías hacer a un profesional cualificado.",
    emergency:
      "Si tú u otra persona podéis estar en peligro, contacta ahora mismo con los servicios de emergencia locales (por ejemplo, el 112).",
    uncertainty: "Se desconoce tu situación completa, así que estas preguntas son solo un punto de partida general.",
    professional: { general: "un profesional cualificado", medical: "un médico", legal: "un abogado", financial: "un asesor financiero autorizado", safety: "los servicios de emergencia o de apoyo" },
    questions: [
      "¿Qué información debería llevar al hablar de esto con {pro}?",
      "¿Qué podría preguntar a {pro} sobre los posibles riesgos y consecuencias de cada opción?",
      "¿Qué más debería aclarar con {pro} antes de decidir?",
    ],
    reason: "La valoración de un profesional cualificado es importante en este tipo de decisión.",
  },
  it: {
    disclaimer:
      "Questi suggerimenti servono solo per il brainstorming; non esiste un'unica risposta giusta e la decisione è tua. L'IA può sbagliare.",
    highRiskDisclaimer:
      "Questo argomento può richiedere un parere professionale. L'app non dà raccomandazioni qui; offre solo domande generali da porre a un professionista qualificato.",
    emergency:
      "Se tu o qualcun altro potreste essere in pericolo, contatta subito i servizi di emergenza locali (ad esempio il 112).",
    uncertainty: "La tua situazione completa non è nota, quindi queste domande sono solo un punto di partenza generale.",
    professional: { general: "un professionista qualificato", medical: "un medico", legal: "un avvocato", financial: "un consulente finanziario abilitato", safety: "i servizi di emergenza o di supporto" },
    questions: [
      "Quali informazioni dovrei portare parlando di questo con {pro}?",
      "Cosa potrei chiedere a {pro} sui possibili rischi e conseguenze di ogni opzione?",
      "Cos'altro dovrei chiarire con {pro} prima di decidere?",
    ],
    reason: "Il parere di un professionista qualificato è importante per questo tipo di decisione.",
  },
};

export function textsFor(locale: string): LangTexts {
  const lang = locale.slice(0, 2).toLowerCase();
  return (TEXTS as Record<string, LangTexts>)[lang] ?? TEXTS.en;
}

export function professionalQuestions(locale: string, category: RiskCategory | "general") {
  const t = textsFor(locale);
  const pro = t.professional[category];
  return t.questions.map((q) => {
    const text = q.replace("{pro}", pro);
    return { text: text.charAt(0).toUpperCase() + text.slice(1), kind: "criterion" as const, forOption: null, reason: t.reason };
  });
}
