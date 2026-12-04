CREATE OR REPLACE FUNCTION get_entries_for_entry_parser(
    p_limit integer,
    p_pattern text DEFAULT NULL,
    p_lang text DEFAULT 'en'
)
RETURNS TABLE (
    entry text,
    lang text
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        e."entry",
        e.lang
    FROM "entry" e
    WHERE COALESCE(e.reviewed_status, '') NOT LIKE '1%'
      AND e.lang = COALESCE(NULLIF(trim(p_lang), ''), 'en')
      --AND (e.length = 7)
      AND (p_pattern IS NULL OR p_pattern = '' OR e.entry LIKE p_pattern)
      --AND COALESCE(e.reviewed_status, '') <> 'Failed parse'
    ORDER BY random()
    LIMIT p_limit;
END;
$$;
