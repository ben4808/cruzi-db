CREATE OR REPLACE FUNCTION get_entries_for_familiarity_generator_top_50(
    p_limit integer,
    p_lang text DEFAULT 'en'
)
RETURNS TABLE (
    entry text,
    lang text,
    display_text text,
    classification text,
    base_form text,
    unity_bucket text,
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
        inflected_base_form_for_entry(e."entry", e.lang) AS base_form,
        e.unity_bucket,
        COALESCE(
            (
                SELECT jsonb_agg(
                    jsonb_build_object(
                        'secondary_class', esc.secondary_class,
                        'secondary_display', esc.secondary_display,
                        'secondary_base_form', esc.secondary_base_form,
                        'unity_bucket', esc.unity_bucket
                    )
                )
                FROM entry_secondary_class esc
                WHERE esc."entry" = e."entry"
                  AND esc.lang = e.lang
            ),
            '[]'::jsonb
        ) AS secondary_classes
    FROM "entry" e
    WHERE e.reviewed_status = '12'
      AND e.lang = COALESCE(NULLIF(trim(p_lang), ''), 'en')
      AND e.display_text IS NOT NULL
      AND TRIM(e.display_text) <> ''
      AND e.classification IS DISTINCT FROM 'Nonsense'
      AND e.unity_bucket IS DISTINCT FROM 'Nonsense'
      --AND e.length = 7
    ORDER BY random()
    LIMIT p_limit;
END;
$$;
