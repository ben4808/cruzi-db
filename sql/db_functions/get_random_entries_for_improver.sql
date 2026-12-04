CREATE OR REPLACE FUNCTION get_random_entries_for_improver(
    p_limit integer,
    p_lang text DEFAULT 'en'
)
RETURNS TABLE (
    entry text,
    lang text,
    display_text text,
    classification text,
    unity_bucket text,
    familiarity_bucket text,
    quality_bucket text,
    crossword_bucket text,
    base_form text,
    human_reviewed boolean,
    is_vulgar boolean,
    is_sensitive boolean,
    is_gross boolean,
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
        e.unity_bucket,
        e.familiarity_bucket,
        e.quality_bucket,
        e.crossword_bucket,
        e.base_form,
        COALESCE(e.human_reviewed, false) AS human_reviewed,
        EXISTS (
            SELECT 1
            FROM entry_tags et
            WHERE et."entry" = e."entry"
              AND et.lang = e.lang
              AND lower(et.tag) = 'vulgar'
        ) AS is_vulgar,
        EXISTS (
            SELECT 1
            FROM entry_tags et
            WHERE et."entry" = e."entry"
              AND et.lang = e.lang
              AND lower(et.tag) = 'sensitive'
        ) AS is_sensitive,
        EXISTS (
            SELECT 1
            FROM entry_tags et
            WHERE et."entry" = e."entry"
              AND et.lang = e.lang
              AND lower(et.tag) = 'gross'
        ) AS is_gross,
        COALESCE(
            (
                SELECT jsonb_agg(
                    jsonb_build_object(
                        'secondary_class', esc.secondary_class,
                        'secondary_display', esc.secondary_display,
                        'secondary_base_form', esc.secondary_base_form,
                        'unity_bucket', esc.unity_bucket,
                        'familiarity_bucket', esc.familiarity_bucket
                    )
                )
                FROM entry_secondary_class esc
                WHERE esc."entry" = e."entry"
                  AND esc.lang = e.lang
            ),
            '[]'::jsonb
        ) AS secondary_classes
    FROM "entry" e
    WHERE e.lang = COALESCE(NULLIF(trim(p_lang), ''), 'en')
    ORDER BY random()
    LIMIT GREATEST(COALESCE(p_limit, 0), 0);
END;
$$;
