CREATE OR REPLACE FUNCTION get_entries_for_unity_generator_top_50(
    p_limit integer,
    p_lang text DEFAULT 'en'
)
RETURNS TABLE (
    entry text,
    lang text,
    display_text text,
    classification text,
    secondary_classes jsonb
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        e."entry",
        e.lang,
        e.display_text,
        e.classification,
        COALESCE(
            (
                SELECT jsonb_agg(
                    jsonb_build_object(
                        'secondary_class', esc.secondary_class,
                        'secondary_display', esc.secondary_display,
                        'secondary_base_form', esc.secondary_base_form
                    )
                )
                FROM entry_secondary_class esc
                WHERE esc."entry" = e."entry"
                  AND esc.lang = e.lang
            ),
            '[]'::jsonb
        ) AS secondary_classes
    FROM "entry" e
    WHERE e.reviewed_status = '1'
      AND e.lang = COALESCE(NULLIF(trim(p_lang), ''), 'en')
      AND e.display_text IS NOT NULL
      AND e.classification <> 'Nonsense'
      AND TRIM(e.display_text) <> ''
    ORDER BY random()
    LIMIT p_limit;
END;
$$;
