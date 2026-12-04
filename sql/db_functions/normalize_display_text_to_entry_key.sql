-- Two-argument form: Spanish keeps ñ and accented vowels in the key; other langs strip diacritics.
CREATE OR REPLACE FUNCTION normalize_display_text_to_entry_key(p_text text, p_lang text)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
PARALLEL SAFE
AS $$
DECLARE
  result text;
  lang text := lower(trim(coalesce(p_lang, '')));
BEGIN
  IF lang = 'es' THEN
    result := upper(coalesce(p_text, ''));
    -- upper() is locale-dependent; map remaining Spanish/Latin lowercase diacritics explicitly.
    result := translate(
      result,
      'áéíóúüñàèìòùäëïöâêîôûãõÿý',
      'ÁÉÍÓÚÜÑÀÈÌÒÙÄËÏÖÂÊÎÔÛÃÕŸÝ'
    );
    result := regexp_replace(result, '[^A-Z0-9ÁÉÍÓÚÜÑÀÈÌÒÙÄËÏÖÂÊÎÔÛÃÕŸÝ]', '', 'g');
    RETURN result;
  END IF;

  result := upper(
    translate(
      coalesce(p_text, ''),
      'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝŸàáâãäåæçèéêëìíîïðñòóôõöøùúûüýÿāăąćĉċčďđēĕėęěĝğġģĥħĩīĭįıĵķĺļľŀłńņňŋōŏőœŕřśŝşšţťŧũūŭůűųŵŷỹẽĨŨỸ',
      'AAAAAAACEEEEIIIIDNOOOOOOUUUUYYaaaaaaaceeeeiiiidnoooooouuuuyyaaaccccddeeeeegggghhiiiiijklllllnnnnoooorrsssstttuuuuuuwyyeIUY'
    )
  );
  -- Keep ASCII letters and numerals only (accents already stripped above).
  result := regexp_replace(result, '[^A-Z0-9]', '', 'g');
  RETURN result;
END;
$$;

-- One-argument form keeps the historical ASCII-only behavior (used by the English index).
CREATE OR REPLACE FUNCTION normalize_display_text_to_entry_key(p_text text)
RETURNS text
LANGUAGE plpgsql
IMMUTABLE
PARALLEL SAFE
AS $$
BEGIN
  RETURN normalize_display_text_to_entry_key(p_text, NULL);
END;
$$;
