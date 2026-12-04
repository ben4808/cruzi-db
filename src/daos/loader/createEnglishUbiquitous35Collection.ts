import { sqlQuery } from "../../pool/postgres";

const createEnglishUbiquitous35Collection = async (): Promise<number> => {
  const results = await sqlQuery(true, "create_english_ubiquitous_3_5_collection", []);
  return Number(results[0]?.create_english_ubiquitous_3_5_collection ?? 0);
};

export default createEnglishUbiquitous35Collection;
