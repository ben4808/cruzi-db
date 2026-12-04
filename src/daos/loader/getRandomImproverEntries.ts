import { sqlQuery } from "../../pool/postgres";

export interface ImproverSecondaryClass {
  secondaryClass: string;
  secondaryDisplay: string;
  secondaryBaseForm?: string;
  unityBucket?: string;
  familiarityBucket?: string;
}

export interface RandomImproverEntry {
  entry: string;
  lang: string;
  displayText: string;
  classification: string;
  unityBucket: string;
  familiarityBucket: string;
  qualityBucket: string;
  crosswordBucket: string;
  baseForm: string;
  humanReviewed: boolean;
  unpleasant: string;
  secondaryClasses: ImproverSecondaryClass[];
}

function asBoolean(value: unknown): boolean {
  return value === true || value === "true" || value === "t";
}

function asText(value: unknown): string {
  return value == null ? "" : String(value);
}

function unpleasantFromFlags(isVulgar: boolean, isSensitive: boolean, isGross: boolean): string {
  if (isVulgar) return "Vulgar";
  if (isSensitive) return "Sensitive";
  if (isGross) return "Gross";
  return "";
}

function parseSecondaryClasses(raw: unknown): ImproverSecondaryClass[] {
  const items = typeof raw === "string" ? JSON.parse(raw) : raw;
  if (!Array.isArray(items)) {
    return [];
  }

  return items
    .map((item) => ({
      secondaryClass: asText(item.secondary_class).trim(),
      secondaryDisplay: asText(item.secondary_display).trim(),
      secondaryBaseForm: asText(item.secondary_base_form).trim() || undefined,
      unityBucket: asText(item.unity_bucket).trim() || undefined,
      familiarityBucket: asText(item.familiarity_bucket).trim() || undefined,
    }))
    .filter((item) => item.secondaryClass && item.secondaryDisplay);
}

const getRandomImproverEntries = async (
  limit: number = 10,
  lang: string = "en",
): Promise<RandomImproverEntry[]> => {
  const results = await sqlQuery(true, "get_random_entries_for_improver", [
    { name: "p_limit", value: limit },
    { name: "p_lang", value: lang },
  ]);

  return results.map((row) => {
    const isVulgar = asBoolean(row.is_vulgar);
    const isSensitive = asBoolean(row.is_sensitive);
    const isGross = asBoolean(row.is_gross);
    return {
      entry: asText(row.entry),
      lang: asText(row.lang) || "en",
      displayText: asText(row.display_text),
      classification: asText(row.classification),
      unityBucket: asText(row.unity_bucket),
      familiarityBucket: asText(row.familiarity_bucket),
      qualityBucket: asText(row.quality_bucket),
      crosswordBucket: asText(row.crossword_bucket),
      baseForm: asText(row.base_form),
      humanReviewed: asBoolean(row.human_reviewed),
      unpleasant: unpleasantFromFlags(isVulgar, isSensitive, isGross),
      secondaryClasses: parseSecondaryClasses(row.secondary_classes),
    };
  });
};

export default getRandomImproverEntries;
