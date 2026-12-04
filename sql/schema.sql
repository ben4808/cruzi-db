/*
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO postgres;
GRANT ALL ON SCHEMA public TO public;
*/

create table publication (
  id text not null primary key,
  "name" text not null
);

create table "user" (
  id text not null primary key,
  email text not null unique,
  first_name text,
  last_name text,
  native_lang text,
  created_at timestamp not null default now()
);

create table user_settings (
  user_id text not null primary key references "user"(id) on delete cascade,
  crossword_solver_minigame boolean not null default false
);

create table "entry" (
  "entry" text not null,
  lang text not null,
  "length" int not null,
  display_text text,
  base_form text,
  classification text,
  
  unity_bucket text,
  unity_score int,
  familiarity_bucket text,
  familiarity_score int,
  quality_bucket text,
  quality_score int,
  crossword_bucket text,
  domain text,

  loading_status text,
  reviewed_status text,
  human_reviewed boolean not null default false,
  clues_generated boolean not null default false,
  primary key("entry", lang)
);

create table inflected_entry (
  base_entry text not null,
  inflected_entry text not null,
  lang text not null,
  display_text text,
  inflected_type text,
  is_common boolean not null default true,
  primary key(base_entry, inflected_entry, lang),
  foreign key (base_entry, lang) references "entry"("entry", lang) on delete cascade,
  foreign key (inflected_entry, lang) references "entry"("entry", lang) on delete cascade
);

create table entry_relationship (
  id serial primary key,
  "entry" text not null,
  lang text not null,
  related_entry text not null,
  related_lang text not null,
  relationship_type text not null
);

create table entry_secondary_class (
  "entry" text not null,
  lang text not null,
  secondary_class text not null,
  secondary_display text not null,
  secondary_base_form text,
  unity_bucket text,
  familiarity_bucket text,
  quality_bucket text,
  primary key("entry", lang, secondary_class, secondary_display)
);

create table puzzle (
  id text not null primary key,
  publication_id text,
  "date" date not null,
  lang text not null default 'en',
  author text,
  title text not null,
  copyright text,
  notes text,
  width int not null,
  height int not null,
  source_link text
);

create table magic_puzzle (
  id text not null primary key,
  lang text not null default 'en',
  width int not null,
  height int not null,
  created_at timestamp not null default now(),
  seed_answer text not null
);

create table clue_collection (
  id text not null primary key,
  puzzle_id text references puzzle(id) on delete set null,
  magic_puzzle_id text references magic_puzzle(id) on delete set null,
  title text not null,
  lang text not null,
  author text, -- One of author or creator_id might be populated
  creator_id text references "user"(id) on delete set null,
  "description" text,
  is_private boolean not null default false,
  created_date timestamp not null,
  modified_date timestamp not null,
  metadata1 text, -- AI composite score
  metadata2 text,
  "source" text, -- Book it came from? AI source? Important in case I need to remove copyrighted data.
  clue_count int not null default 0
);

create table sense (
  id text not null primary key,
  "entry" text not null,
  lang text not null,
  display_text text,
  summary text,
  "definition" text,
  part_of_speech text,
  classification text,
  unity_bucket text,
  familiarity_bucket text,
  quality_bucket text,
  domain text,
  similar_entries text[],
  reviewed_status text,
  references_attempted boolean not null default false,
  lore_attempted boolean not null default false,
  foreign key ("entry", lang) references "entry"("entry", lang) on delete cascade
);

create table entry_tags (
  "entry" text not null,
  lang text not null,
  tag text not null,
  "value" text,
  primary key("entry", lang, tag),
  foreign key ("entry", lang) references "entry"("entry", lang) on delete cascade
);

create table sense_entry_translation (
  sense_id text not null references sense(id) on delete cascade,
  "entry" text not null,
  translation_lang text not null,
  natural_translations text[],
  colloquial_translations text[],
  primary key(sense_id, "entry", translation_lang)
);

create table sense_reference (
  id text not null primary key,
  sense_id text not null references sense(id) on delete cascade,
  reference_type text not null,
  reference_text text not null,
  reference_source text,
  reference_url text
);

create table sense_lore (
  id serial primary key,
  sense_id text not null references sense(id) on delete cascade,
  lore_text text not null
);

create table sense_tags (
  sense_id text not null references sense(id) on delete cascade,
  tag text not null,
  "value" text,
  primary key(sense_id, tag)
);

create table example_sentence (
  id text not null primary key,
  sense_id text not null references sense(id) on delete cascade
);

create table example_sentence_translation (
  example_sentence_id text not null references example_sentence(id) on delete cascade,
  translation_lang text not null,
  sentence text not null,
  primary key(example_sentence_id, translation_lang)
);

create table example_sentence_improvement (
  id text not null primary key,
  example_sentence_id text not null references example_sentence(id) on delete cascade,
  old_sentence text not null,
  new_sentence text not null,
  new_translation text not null
);

create table entry_sentence (
  id text not null primary key,
  "entry" text not null,
  original_lang text not null,
  original_sentence text not null,
  translated_lang text,
  translated_sentence text
);

create table clue (
  id text not null primary key,
  "entry" text not null, -- in some cases only for reference if there is a sense provided
  lang text not null, -- in some cases only for reference if there is a sense provided
  sense_id text references sense(id) on delete set null, -- optional, if linked to a specific sense
  custom_clue text,
  custom_display_text text,
  custom_translation text,
  match_attempted boolean not null default false
);

create table collection__clue (
  collection_id text not null references clue_collection(id) on delete cascade,
  clue_id text not null references clue(id) on delete cascade,
  "order" int not null,
  metadata1 text, -- Clue index in puzzle
  metadata2 text,
  primary key(collection_id, clue_id)
);

create table user__collection (
  user_id text not null references "user"(id) on delete cascade,
  collection_id text not null references clue_collection(id) on delete cascade,
  unseen int not null default 0,
  in_progress int not null default 0,
  completed int not null default 0,
  hints_used int not null default 0,
  collection_completed boolean not null default false, -- for crosswords where they might only complete entries 6 letters or longer
  primary key(user_id, collection_id)
);

create table user__clue (
  user_id text not null references "user"(id) on delete cascade,
  clue_id text not null references clue(id) on delete cascade,
  correct_solves_needed int not null default 2,
  correct_solves int not null default 0,
  incorrect_solves int not null default 0,
  last_solve date,
  primary key(user_id, clue_id)
);

create table generated_clue (
  id serial primary key,
  "entry" text not null,
  lang text not null,
  generated_clue text not null,
  is_seedword boolean not null default false,
  clue_type text,
  times_used int not null default 0,
  generated_at timestamp not null default now()
);

create table community_clue (
  id serial primary key,
  "entry" text not null,
  lang text not null,
  clue text not null,
  times_used int not null default 0,
  submitted_at timestamp not null default now()
);

create table user__puzzle_clue (
  user_id text not null references "user"(id) on delete cascade,
  clue_id text not null references clue(id) on delete cascade,
  hints_used int not null default 0,
  primary key(user_id, clue_id)
);

create table entry_info_queue (
  id serial primary key,
  "entry" text not null,
  lang text not null,
  added_at timestamp not null default now()
);

create table example_sentence_queue (
  id serial primary key,
  sense_id text not null references sense(id) on delete cascade,
  added_at timestamp not null default now()
);

create table collection_access (
  collection_id text not null references clue_collection(id) on delete cascade,
  user_id text not null references "user"(id) on delete cascade,
  primary key(collection_id, user_id)
);

create table crossword_processing_queue (
  id serial primary key,
  puzzle_id text not null references puzzle(id) on delete cascade,
  added_at timestamp not null default now()
);

create table phrase_generator_queue (
  id serial primary key,
  prompt text not null,
  lang text not null,
  added_at timestamp not null default now()
);

create table phrase_generator_result (
  id serial primary key,
  prompt text not null,
  "entry" text not null,
  lang text not null,
  base_form text,
  is_vulgar boolean,
  classification text,
  display_text text,
  unity_bucket text,
  familiarity_bucket text,
  added_at timestamp not null default now()
);

create table short_phrase_result (
  id serial primary key,
  prompt text not null,
  "entry" text not null,
  lang text not null,
  classification text,
  display_text text,
  base_form text,
  is_vulgar boolean,
  unity_bucket text,
  frequency text,
  familiarity_bucket text
);

create table short_phrase_summary (
  result_id int not null references short_phrase_result(id) on delete cascade,
  "entry" text not null,
  lang text not null,
  summary text not null,
  frequency text not null
);

create table short_phrase_queue (
  prompt text not null,
  lang text not null,
  "length" int not null,
  added_at timestamp not null default now(),
  primary key(prompt, lang)
);

create table friendly_words_game (
  id text not null primary key,
  game_code text,
  title text not null,
  host_player_id text not null,
  "status" text not null default 'lobby', -- lobby | playing | completed
  lang text not null default 'en', -- en | es
  created_at timestamp not null default now(),
  completed_at timestamp,
  player1 text,
  player2 text,
  player3 text,
  player4 text,
  waitlist jsonb not null default '[]'::jsonb,
  "state" jsonb not null default '{}'::jsonb
);

create table friendly_words_turn (
  id text not null primary key,
  game_id text not null references friendly_words_game(id) on delete cascade,
  player text not null,
  turn_number int not null,
  rack text not null,
  "action" text not null,
  gross_score int,
  total_multiplier text,
  net_score int,
  start_score int not null default 0,
  end_score int not null default 0
);

create table friendly_words_played_word (
  id text not null primary key,
  turn_id text not null,
  "entry" text not null,
  lang text not null,
  gross_score int not null default 0,
  multiplier text not null
);

create table friendly_words_rating (
  played_word_id text not null,
  player_id text not null,
  "entry" text not null,
  lang text not null,
  multiplier text not null,
  -- whether the rating was updated by the player from its original word list rating
  was_updated boolean not null default false,
  primary key(played_word_id, player_id)
);

-- Indexes
create index ix_clue_collection_created_date on clue_collection(created_date asc);
create index ix_puzzle_publication_date on puzzle(publication_id, "date");
create index ix_clue_collection_puzzle_id on clue_collection(puzzle_id);
create index ix_collection__clue_collection_order on collection__clue(collection_id, "order");
create index ix_user__collection_user_id on user__collection(user_id);
create index ix_sense_entry_lang on sense("entry", lang);
create index ix_inflected_entry_inflected_lang on inflected_entry(inflected_entry, lang);
create index ix_inflected_entry_base_lang on inflected_entry(base_entry, lang);
-- Unique among assigned codes only; multiple rows may have NULL game_code.
create unique index ux_friendly_words_game_code on friendly_words_game(game_code) where game_code is not null;
create index ix_friendly_words_turn_game_id on friendly_words_turn(game_id, turn_number);
create index ix_friendly_words_played_word_turn_id on friendly_words_played_word(turn_id);
CREATE INDEX ix_entry_en_normalized_key
  ON "entry" ((normalize_display_text_to_entry_key("entry")))
  WHERE lang = 'en';
