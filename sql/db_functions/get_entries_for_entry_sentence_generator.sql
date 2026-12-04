CREATE OR REPLACE FUNCTION get_entries_for_entry_sentence_generator(
    p_limit integer,
    p_lang text DEFAULT 'en'
)
RETURNS TABLE (
    entry text,
    lang text,
    display_text text
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        e."entry",
        e.lang,
        COALESCE(NULLIF(trim(e.display_text), ''), e."entry") AS display_text
    FROM "entry" e
    WHERE e.lang = COALESCE(NULLIF(trim(p_lang), ''), 'en')
      AND (e.familiarity_bucket in ('Ubiquitous'))
      AND (e.unity_bucket in ('Concept', 'Collocation'))
      AND (e.length >= 3 and e.length <= 5)
      AND NOT EXISTS (
          SELECT 1
          FROM entry_sentence es
          WHERE es."entry" = e."entry"
            AND es.original_lang = e.lang
      )
    ORDER BY random()
    LIMIT p_limit;
END;
$$;
