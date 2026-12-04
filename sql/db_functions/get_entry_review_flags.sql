CREATE OR REPLACE FUNCTION get_entry_review_flags(
    p_items jsonb
)
RETURNS TABLE (
    entry text,
    lang text,
    human_reviewed boolean
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        e."entry",
        e.lang,
        COALESCE(e.human_reviewed, false) AS human_reviewed
    FROM jsonb_array_elements(COALESCE(p_items, '[]'::jsonb)) AS elem
    JOIN "entry" e
      ON e."entry" = elem->>'entry'
     AND e.lang = elem->>'lang';
END;
$$;
