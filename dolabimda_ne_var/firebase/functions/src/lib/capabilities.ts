/**
 * Computes the public `config/capabilities` document from what is ACTUALLY
 * configured. A flag is never true when its provider is missing.
 */
export interface CapabilityInputs {
  aiProvider: string; aiModel: string; aiKeyPresent: boolean; supportedAiProviders: string[];
  playPackage: string; premiumProductIds: string[];
  tryOnProvider: string; tryOnAdapters: string[];
  weatherProvider: string; weatherAdapters: string[];
  /** true only when evaluated by/for deployed functions. */
  functionsDeployed: boolean;
}

export interface Capabilities {
  ai: boolean; tryOn: boolean; billing: boolean; weather: boolean;
  cloudSync: boolean; family: boolean; polls: boolean;
}

export function computeCapabilities(i: CapabilityInputs): Capabilities {
  const deployed = i.functionsDeployed;
  return {
    ai: deployed && i.aiKeyPresent && !!i.aiModel && i.supportedAiProviders.includes(i.aiProvider),
    billing: deployed && !!i.playPackage && i.premiumProductIds.length > 0,
    tryOn: deployed && !!i.tryOnProvider && i.tryOnAdapters.includes(i.tryOnProvider),
    weather: deployed && !!i.weatherProvider && i.weatherAdapters.includes(i.weatherProvider),
    cloudSync: deployed,
    family: deployed,
    polls: deployed,
  };
}

/** Parses a dotenv-style file (KEY=VALUE, # comments, optional quotes). */
export function parseDotenv(text: string): Record<string, string> {
  const out: Record<string, string> = {};
  for (const raw of text.split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const eq = line.indexOf('=');
    if (eq <= 0) continue;
    let v = line.slice(eq + 1).trim();
    if ((v.startsWith('"') && v.endsWith('"')) || (v.startsWith("'") && v.endsWith("'"))) v = v.slice(1, -1);
    out[line.slice(0, eq).trim()] = v;
  }
  return out;
}
