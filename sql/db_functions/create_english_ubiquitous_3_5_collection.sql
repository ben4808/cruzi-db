CREATE OR REPLACE FUNCTION create_english_ubiquitous_3_5_collection()
RETURNS integer
LANGUAGE plpgsql
AS $$
DECLARE
    v_collection_id text := 'english_ubiquitous_3_5_letters';
    v_clue_count integer;
BEGIN
    DELETE FROM clue c
    USING collection__clue cc
    WHERE cc.collection_id = v_collection_id
      AND cc.clue_id = c.id;

    INSERT INTO clue_collection (
        id,
        title,
        lang,
        author,
        "description",
        is_private,
        created_date,
        modified_date,
        "source",
        clue_count
    )
    VALUES (
        v_collection_id,
        'English Ubiquitous 3-5 letters',
        'en',
        'Cruzi',
        'Example sentences for ubiquitous English entries of 3-5 letters.',
        false,
        now(),
        now(),
        'entry_sentence',
        0
    )
    ON CONFLICT (id) DO UPDATE SET
        title = EXCLUDED.title,
        lang = EXCLUDED.lang,
        author = EXCLUDED.author,
        "description" = EXCLUDED."description",
        is_private = EXCLUDED.is_private,
        modified_date = now(),
        "source" = EXCLUDED.source;

    INSERT INTO clue (
        id,
        "entry",
        lang,
        custom_clue,
        custom_display_text,
        custom_translation
    )
    SELECT
        es.id,
        es."entry",
        es.original_lang,
        es.original_sentence,
        e.display_text,
        es.translated_sentence
    FROM entry_sentence es
    LEFT JOIN "entry" e
      ON e."entry" = es."entry"
     AND e.lang = es.original_lang
    WHERE es.original_lang = 'en'
    ON CONFLICT (id) DO UPDATE SET
        "entry" = EXCLUDED."entry",
        lang = EXCLUDED.lang,
        custom_clue = EXCLUDED.custom_clue,
        custom_display_text = EXCLUDED.custom_display_text,
        custom_translation = EXCLUDED.custom_translation;

    INSERT INTO collection__clue (
        collection_id,
        clue_id,
        "order"
    )
    SELECT
        v_collection_id,
        es.id,
        row_number() OVER (ORDER BY es."entry", es.id)
    FROM entry_sentence es
    WHERE es.original_lang = 'en';

    GET DIAGNOSTICS v_clue_count = ROW_COUNT;

    UPDATE clue_collection
    SET clue_count = v_clue_count,
        modified_date = now()
    WHERE id = v_collection_id;

    RETURN v_clue_count;
END;
$$;
