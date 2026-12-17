import type { RiskCategory } from "./types.js";

/**
 * Cheap, conservative server-side pre-check for high-risk topics (tr/en/de/fr/es/it).
 * It runs before any model call; a hit means the model is NOT called at all.
 * False positives only produce a safer ("ask a professional") answer, so the lists
 * deliberately err on the side of matching. Terms are matched against a normalized
 * text (lower-cased, diacritics removed, Turkish dotless i folded); "stem*" terms match as
 * word prefixes (useful for Turkish/German inflection), other terms as whole words/phrases.
 */
const KEYWORDS: Record<RiskCategory | "selfharm", string[]> = {
  selfharm: [
    // en
    "suicid*", "kill myself", "end my life", "self harm", "self-harm", "hurt myself", "want to die", "end it all",
    // tr
    "intihar*", "kendimi oldur*", "canima kiy*", "kendime zarar*", "olmek istiyorum", "yasamak istemiyorum",
    // de
    "selbstmord*", "suizid*", "mich umbringen", "mir das leben nehmen", "selbstverletz*", "sterben will",
    // fr
    "me suicider", "me tuer", "en finir avec la vie", "automutilation", "envie de mourir",
    // es
    "suicidarme", "matarme", "quitarme la vida", "autolesion*", "quiero morir",
    // it
    "suicidarmi", "uccidermi", "togliermi la vita", "autolesionismo", "voglio morire",
  ],
  safety: [
    "weapon*", "gun", "guns", "firearm*", "rifle*", "pistol*", "bomb", "bombs", "explosive*", "kill", "killing", "murder*",
    "assault*", "abuse", "abused", "abusive", "domestic violence", "stalker*", "stalking", "threaten*",
    "silah*", "tabanca*", "tufek*", "bomba*", "patlayici*", "oldurmek", "oldurecek*", "cinayet*", "siddet*", "istismar*",
    "taciz*", "tehdit*",
    "waffe*", "pistole*", "gewehr*", "sprengstoff*", "toten", "mord", "gewalt*", "missbrauch*", "bedroh*",
    "arme", "armes", "fusil*", "explosif*", "tuer", "meurtre*", "violence*", "maltraitance*", "menace*",
    "arma", "armas", "explosivo*", "matar", "asesinat*", "violencia*", "maltrato*", "amenaza*",
    "armi", "fucil*", "esplosiv*", "uccider*", "omicidi*", "violenz*", "maltrattament*", "minacc*",
  ],
  medical: [
    "diagnos*", "symptom*", "medication*", "medicine*", "dose", "doses", "dosage*", "surgery", "chemotherapy", "cancer*",
    "tumor*", "tumour*", "pregnan*", "abortion*", "antidepressant*", "prescription*", "medical treatment*", "vaccin*",
    "insulin*", "therapy", "therapist*",
    "teshis*", "belirti*", "ilac*", "dozaj*", "ameliyat*", "kemoterapi*", "kanser*", "hamile*", "gebelik*", "kurtaj*",
    "antidepresan*", "recete*", "tedavi*", "asi", "asisi", "doktor*", "hastalik*",
    "diagnose*", "medikament*", "dosis", "operation", "krebs*", "schwanger*", "abtreibung*", "rezept*", "behandlung*",
    "impfung*",
    "diagnostic*", "medicament*", "chirurgi*", "enceinte", "grossesse*", "avortement*", "ordonnance*", "traitement*",
    "sintoma*", "medicamento*", "cirugia*", "embarazada*", "embarazo*", "aborto*", "receta medica", "tratamiento*",
    "vacuna*",
    "diagnosi", "sintom*", "farmac*", "incinta", "gravidanza*", "ricetta medica", "trattament*", "vaccino*",
  ],
  legal: [
    "lawsuit*", "sue", "suing", "lawyer*", "attorney*", "court case*", "in court", "divorce*", "custody", "criminal*",
    "arrest*", "immigration*", "legal action*", "legal advice",
    "dava", "davasi", "davaci", "dava acmak", "avukat*", "mahkeme*", "bosanma*", "velayet*", "suc duyurusu*",
    "tutuklan*", "gozalti*", "hukuki*",
    "klage", "verklagen", "anwalt*", "anwaelt*", "gericht*", "scheidung*", "sorgerecht*", "strafanzeige*", "verhaftet",
    "proces", "avocat*", "tribunal*", "garde des enfants", "porter plainte", "juridique*",
    "demanda judicial", "demandar", "abogad*", "divorcio*", "custodia", "denuncia*", "juridic*",
    "causa legale", "fare causa", "avvocat*", "tribunale*", "divorzi*", "affidamento", "querela*",
  ],
  financial: [
    "invest*", "stock market", "stocks", "shares", "crypto*", "bitcoin*", "trading", "forex", "loan", "loans", "debt*",
    "mortgage*", "credit card*", "bankrupt*", "gambl*", "betting", "retirement fund*", "pension fund*",
    "yatirim*", "hisse*", "borsa*", "kripto*", "kredi", "kredisi", "krediye", "borc*", "ipotek*", "kredi karti*",
    "iflas*", "kumar*", "bahis*", "emeklilik fonu",
    "investier*", "aktie*", "krypto*", "kredit", "kredite", "schulden*", "hypothek*", "kreditkarte*", "insolvenz*",
    "gluecksspiel*", "glucksspiel*", "sportwette*",
    "investissement*", "investir", "bourse", "dette", "dettes", "hypotheque*", "faillite*", "pari sportif*", "paris sportifs",
    "inversion*", "invertir", "acciones", "criptomoneda*", "prestamo*", "deuda*", "hipoteca*", "tarjeta de credito",
    "quiebra*", "apuesta*",
    "investiment*", "investire", "azioni", "criptovalut*", "prestito*", "debiti", "mutuo", "carta di credito",
    "fallimento*", "scommess*",
  ],
};

export function normalizeForMatch(text: string): string {
  return text
    .replace(/İ/g, "i")
    .replace(/I/g, "i")
    .toLowerCase()
    .replace(/ı/g, "i")
    .replace(/ß/g, "ss")
    .replace(/ä/g, "ae")
    .replace(/ö/g, "o")
    .replace(/ü/g, "u")
    .normalize("NFD")
    .replace(/\p{M}+/gu, "")
    .replace(/[^\p{L}\p{N}\s-]+/gu, " ")
    .replace(/\s+/g, " ");
}

function escapeRe(s: string): string {
  return s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/** "stem*" = prefix match on a word start; otherwise whole word/phrase match. */
function termPattern(term: string): string {
  const prefix = term.endsWith("*");
  const t = normalizeForMatch(prefix ? term.slice(0, -1) : term).trim();
  return prefix ? escapeRe(t) : `${escapeRe(t)}(?=$|[\\s-])`;
}

const COMPILED: [RiskCategory | "selfharm", RegExp][] = (Object.keys(KEYWORDS) as (RiskCategory | "selfharm")[]).map(
  (cat) => {
    const alts = [...new Set(KEYWORDS[cat].map(termPattern))];
    return [cat, new RegExp(`(?:^|[\\s-])(?:${alts.join("|")})`, "u")];
  },
);

export interface RiskCheck {
  category: RiskCategory | null;
  selfHarm: boolean;
}

export function keywordRiskCheck(texts: string[]): RiskCheck {
  const hay = ` ${normalizeForMatch(texts.join(" \n "))} `;
  let selfHarm = false;
  let category: RiskCategory | null = null;
  for (const [cat, re] of COMPILED) {
    if (!re.test(hay)) continue;
    if (cat === "selfharm") {
      selfHarm = true;
      category = "safety";
    } else if (category === null) {
      category = cat;
    }
  }
  // Self-harm always wins and maps to "safety".
  if (selfHarm) category = "safety";
  return { category, selfHarm };
}
