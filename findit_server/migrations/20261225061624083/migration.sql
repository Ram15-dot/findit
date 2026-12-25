BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "lost_found_item" (
    "id" bigserial PRIMARY KEY,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "reportType" text NOT NULL,
    "location" text NOT NULL,
    "contactInfo" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "recoveredAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "lost_found_item_report_type_idx" ON "lost_found_item" USING btree ("reportType");
CREATE INDEX "lost_found_item_status_idx" ON "lost_found_item" USING btree ("status");
CREATE INDEX "lost_found_item_created_at_idx" ON "lost_found_item" USING btree ("createdAt");


--
-- MIGRATION VERSION FOR findit
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('findit', '20261225061624083', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261225061624083', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
