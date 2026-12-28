CREATE TABLE "day_statuses" ("date" INTEGER NOT NULL, "marked_complete" INTEGER NOT NULL DEFAULT 0 CHECK ("marked_complete" IN (0, 1)), "rest_day" INTEGER NOT NULL DEFAULT 0 CHECK ("rest_day" IN (0, 1)), "completeness_score" REAL NOT NULL DEFAULT 0.0, "match_result" TEXT NULL, "score" REAL NULL, "score_json" TEXT NULL, "closed_at" INTEGER NULL, "revealed" INTEGER NOT NULL DEFAULT 0 CHECK ("revealed" IN (0, 1)), PRIMARY KEY ("date"));
--
CREATE TABLE "nutrients" ("key" TEXT NOT NULL, "name" TEXT NOT NULL, "unit" TEXT NOT NULL, "category" TEXT NOT NULL, "sort_order" INTEGER NOT NULL, PRIMARY KEY ("key"));
--
CREATE TABLE "foods" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "brand" TEXT NULL, "source" TEXT NOT NULL, "source_ref" TEXT NULL, "food_group" TEXT NULL, "description" TEXT NULL, "verified" INTEGER NOT NULL DEFAULT 0 CHECK ("verified" IN (0, 1)), "default_serving_g" REAL NULL, "created_at" INTEGER NOT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)));
--
CREATE TABLE "food_nutrients" ("food_id" INTEGER NOT NULL REFERENCES foods (id) ON DELETE CASCADE, "nutrient_key" TEXT NOT NULL, "amount" REAL NULL, PRIMARY KEY ("food_id", "nutrient_key"));
--
CREATE TABLE "food_portions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "food_id" INTEGER NOT NULL REFERENCES foods (id) ON DELETE CASCADE, "label" TEXT NOT NULL, "grams" REAL NOT NULL);
--
CREATE TABLE "recipes" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "cooked_weight_g" REAL NULL, "servings" REAL NULL, "notes" TEXT NULL, "created_at" INTEGER NOT NULL, "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)));
--
CREATE TABLE "recipe_ingredients" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "recipe_id" INTEGER NOT NULL REFERENCES recipes (id) ON DELETE CASCADE, "food_id" INTEGER NULL REFERENCES foods (id), "sub_recipe_id" INTEGER NULL REFERENCES recipes (id), "grams" REAL NOT NULL, "portion_label" TEXT NULL, "sort_order" INTEGER NOT NULL DEFAULT 0);
--
CREATE TABLE "meal_templates" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "name" TEXT NOT NULL, "slot" TEXT NULL, "created_at" INTEGER NOT NULL);
--
CREATE TABLE "meal_template_items" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "template_id" INTEGER NOT NULL REFERENCES meal_templates (id) ON DELETE CASCADE, "food_id" INTEGER NULL REFERENCES foods (id), "recipe_id" INTEGER NULL REFERENCES recipes (id), "name" TEXT NOT NULL, "grams" REAL NOT NULL, "nutrients_json" TEXT NULL);
--
CREATE TABLE "log_entries" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "date" INTEGER NOT NULL, "slot" TEXT NOT NULL, "eaten_at" INTEGER NOT NULL, "logged_at" INTEGER NOT NULL, "food_id" INTEGER NULL REFERENCES foods (id), "recipe_id" INTEGER NULL REFERENCES recipes (id), "inline" INTEGER NOT NULL DEFAULT 0 CHECK ("inline" IN (0, 1)), "external" INTEGER NOT NULL DEFAULT 0 CHECK ("external" IN (0, 1)), "name" TEXT NOT NULL, "grams" REAL NOT NULL, "nutrients_json" TEXT NOT NULL, "capture_confidence" REAL NULL, "capture_batch_id" INTEGER NULL, "health_sync_state" TEXT NOT NULL DEFAULT 'pending', "health_uuids_json" TEXT NOT NULL DEFAULT '[]', "external_uuid" TEXT NULL);
--
CREATE TABLE "health_outbox" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "op" TEXT NOT NULL, "entity_id" INTEGER NULL, "payload_json" TEXT NOT NULL DEFAULT '{}', "attempts" INTEGER NOT NULL DEFAULT 0, "last_error" TEXT NULL, "created_at" INTEGER NOT NULL);
--
CREATE TABLE "user_profiles" ("id" INTEGER NOT NULL DEFAULT 1, "display_name" TEXT NOT NULL DEFAULT '', "sex" TEXT NOT NULL, "birth_date" INTEGER NOT NULL, "height_cm" REAL NOT NULL, "activity_level" TEXT NOT NULL, "goal_type" TEXT NOT NULL, "goal_rate_kg_week" REAL NOT NULL, "goal_weight_kg" REAL NULL, "start_weight_kg" REAL NOT NULL, "units" TEXT NOT NULL DEFAULT 'metric', "wake_minute" INTEGER NOT NULL DEFAULT 420, "sleep_minute" INTEGER NOT NULL DEFAULT 1380, "quiet_start" INTEGER NOT NULL DEFAULT 1350, "quiet_end" INTEGER NOT NULL DEFAULT 420, "protein_g_per_kg" REAL NOT NULL DEFAULT 1.8, "check_in_weekday" INTEGER NOT NULL DEFAULT 1, "hide_weight" INTEGER NOT NULL DEFAULT 0 CHECK ("hide_weight" IN (0, 1)), "health_enabled" INTEGER NOT NULL DEFAULT 0 CHECK ("health_enabled" IN (0, 1)), "health_write_nutrition" INTEGER NOT NULL DEFAULT 1 CHECK ("health_write_nutrition" IN (0, 1)), "health_import_dietary" INTEGER NOT NULL DEFAULT 0 CHECK ("health_import_dietary" IN (0, 1)), "activity_adjusted_target" INTEGER NOT NULL DEFAULT 0 CHECK ("activity_adjusted_target" IN (0, 1)), "min_walk_steps" INTEGER NOT NULL DEFAULT 1000, "reminder_toggles_json" TEXT NOT NULL DEFAULT '{}', "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
--
CREATE TABLE "weight_entries" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "at" INTEGER NOT NULL, "kg" REAL NOT NULL, "body_fat_pct" REAL NULL, "source" TEXT NOT NULL, "health_uuid" TEXT NULL, "health_sync_state" TEXT NOT NULL DEFAULT 'pending');
--
CREATE TABLE "steps_hourly" ("date" INTEGER NOT NULL, "hour" INTEGER NOT NULL, "steps" INTEGER NOT NULL, PRIMARY KEY ("date", "hour"));
--
CREATE TABLE "step_intervals" ("start" INTEGER NOT NULL, "end" INTEGER NOT NULL, "steps" INTEGER NOT NULL, PRIMARY KEY ("start", "end"));
--
CREATE TABLE "health_daily" ("date" INTEGER NOT NULL, "metric" TEXT NOT NULL, "value" REAL NOT NULL, PRIMARY KEY ("date", "metric"));
--
CREATE TABLE "workouts" ("uuid" TEXT NOT NULL, "start" INTEGER NOT NULL, "end" INTEGER NOT NULL, "activity_type" TEXT NOT NULL, "kcal" REAL NULL, "source_name" TEXT NULL, PRIMARY KEY ("uuid"));
--
CREATE TABLE "quests" ("id" TEXT NOT NULL, "date" INTEGER NOT NULL, "type" TEXT NOT NULL, "title" TEXT NOT NULL, "description" TEXT NOT NULL, "params_json" TEXT NOT NULL DEFAULT '{}', "window_start" INTEGER NULL, "window_end" INTEGER NULL, "status" TEXT NOT NULL, "xp" INTEGER NOT NULL, "verification" TEXT NOT NULL, "comeback" INTEGER NOT NULL DEFAULT 0 CHECK ("comeback" IN (0, 1)), "manual_done" INTEGER NOT NULL DEFAULT 0 CHECK ("manual_done" IN (0, 1)), "completed_at" INTEGER NULL, PRIMARY KEY ("id"));
--
CREATE TABLE "xp_events" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "date" INTEGER NOT NULL, "amount" INTEGER NOT NULL, "reason" TEXT NOT NULL);
--
CREATE TABLE "achievements" ("id" TEXT NOT NULL, "unlocked_at" INTEGER NOT NULL, "seen" INTEGER NOT NULL DEFAULT 0 CHECK ("seen" IN (0, 1)), PRIMARY KEY ("id"));
--
CREATE TABLE "rank_states" ("id" INTEGER NOT NULL DEFAULT 1, "points" INTEGER NOT NULL, "xp" INTEGER NOT NULL, "level" INTEGER NOT NULL, "boss_json" TEXT NULL, "codex_json" TEXT NOT NULL DEFAULT '{}', "records_json" TEXT NOT NULL DEFAULT '{}', "last_seen_division" INTEGER NOT NULL DEFAULT 0, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
--
CREATE VIRTUAL TABLE food_fts USING fts5(name, description, content='foods', content_rowid='id', tokenize='unicode61 remove_diacritics 2');
--
CREATE TABLE "engine_snapshots" ("date" INTEGER NOT NULL, "trend_kg" REAL NULL, "tdee_estimate" REAL NOT NULL, "tdee_confidence" TEXT NOT NULL, "tdee_reason" TEXT NOT NULL, "bmr" REAL NOT NULL, "target_kcal" REAL NOT NULL, "protein_g" REAL NOT NULL, "fat_g" REAL NOT NULL, "carbs_g" REAL NOT NULL, "fiber_g" REAL NOT NULL, "floor_kcal" REAL NOT NULL, "drift_state" TEXT NOT NULL, "drift_reason" TEXT NOT NULL, "step_goal" INTEGER NOT NULL, "check_in_date" INTEGER NULL, "extras_json" TEXT NOT NULL DEFAULT '{}', PRIMARY KEY ("date"));
--
CREATE TABLE "capture_batches" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "raw_text" TEXT NOT NULL, "parsed_json" TEXT NULL, "created_at" INTEGER NOT NULL, "result" TEXT NOT NULL, "item_count" INTEGER NOT NULL DEFAULT 0);
--
CREATE TABLE "health_sync_states" ("data_type" TEXT NOT NULL, "anchor" TEXT NULL, "last_sync_at" INTEGER NULL, "status" TEXT NOT NULL DEFAULT 'never', "last_error" TEXT NULL, PRIMARY KEY ("data_type"));
--
CREATE TABLE "reminder_stats" ("type" TEXT NOT NULL, "consecutive_ignores" INTEGER NOT NULL DEFAULT 0, "last_fired_at" INTEGER NULL, "last_opened_at" INTEGER NULL, PRIMARY KEY ("type"));
--
CREATE TABLE "streak_states" ("id" INTEGER NOT NULL DEFAULT 1, "logging_streak" INTEGER NOT NULL, "best_logging_streak" INTEGER NOT NULL, "win_streak" INTEGER NOT NULL, "best_win_streak" INTEGER NOT NULL, "shields" INTEGER NOT NULL, "shields_used" INTEGER NOT NULL, PRIMARY KEY ("id"));
--
CREATE INDEX idx_log_date ON log_entries(date);
--
CREATE INDEX idx_log_food ON log_entries(food_id);
--
CREATE INDEX idx_weight_at ON weight_entries(at);
--
CREATE INDEX idx_quest_date ON quests(date);
--
CREATE TRIGGER foods_ai AFTER INSERT ON foods BEGIN
  INSERT INTO food_fts(rowid, name, description) VALUES (new.id, new.name, coalesce(new.description, ''));
END;
--
CREATE TRIGGER foods_ad AFTER DELETE ON foods BEGIN
  INSERT INTO food_fts(food_fts, rowid, name, description) VALUES ('delete', old.id, old.name, coalesce(old.description, ''));
END;
--
CREATE TRIGGER foods_au AFTER UPDATE ON foods BEGIN
  INSERT INTO food_fts(food_fts, rowid, name, description) VALUES ('delete', old.id, old.name, coalesce(old.description, ''));
  INSERT INTO food_fts(rowid, name, description) VALUES (new.id, new.name, coalesce(new.description, ''));
END;
