import { sqlQuery } from "../../pool/postgres";

export interface EntryReviewFlag {
  entry: string;
  lang: string;
  humanReviewed: boolean;
}

function asBoolean(value: unknown): boolean {
  return value === true || value === "true" || value === "t";
}

const getEntryReviewFlags = async (
  items: Array<{ entry: string; lang: string }>,
): Promise<EntryReviewFlag[]> => {
  if (items.length === 0) {
    return [];
  }

  const results = await sqlQuery(true, "get_entry_review_flags", [
    {
      name: "p_items",
      value: items.map((item) => ({ entry: item.entry, lang: item.lang })),
    },
  ]);

  return results.map((row) => ({
    entry: String(row.entry),
    lang: String(row.lang),
    humanReviewed: asBoolean(row.human_reviewed),
  }));
};

export default getEntryReviewFlags;
