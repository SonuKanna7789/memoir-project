-- Memoir API — Complete Database Schema
-- Run this in Supabase SQL Editor (Project → SQL Editor → New Query)
-- EF Core stores enums as integers: values listed in comments below each column

-- ── Users ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "Users" (
    "Id"           UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "FullName"     VARCHAR(200) NOT NULL DEFAULT '',
    "Email"        VARCHAR(256) NOT NULL DEFAULT '',
    "PasswordHash" TEXT         NOT NULL DEFAULT '',
    "AvatarUrl"    TEXT,
    "CreatedAt"    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt"    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS "IX_Users_Email" ON "Users" ("Email");

-- ── Memories ───────────────────────────────────────────────────────────────
-- Type:  0=PersonalMemory, 1=BestMoment, 2=VoiceNote, 3=ImportantEvent, 4=Gratitude
-- Mood:  0=Happy, 1=Sad, 2=Excited, 3=Peaceful, 4=Grateful, 5=Nostalgic
CREATE TABLE IF NOT EXISTS "Memories" (
    "Id"        UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"    UUID         NOT NULL,
    "Type"      INTEGER      NOT NULL DEFAULT 0,
    "Title"     VARCHAR(500) NOT NULL DEFAULT '',
    "Content"   TEXT         NOT NULL DEFAULT '',
    "Mood"      INTEGER      NOT NULL DEFAULT 0,
    "Date"      TIMESTAMPTZ  NOT NULL,
    "CreatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_Memories_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS "IX_Memories_UserId_Date" ON "Memories" ("UserId", "Date");

-- ── FinanceRecords ─────────────────────────────────────────────────────────
-- Type:  0=ShoppingBill, 1=BankDeposit, 2=BankWithdrawal,
--        3=MoneyLent, 4=MoneyBorrowed, 5=Expense, 6=Income
CREATE TABLE IF NOT EXISTS "FinanceRecords" (
    "Id"         UUID            NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"     UUID            NOT NULL,
    "Type"       INTEGER         NOT NULL DEFAULT 0,
    "Amount"     DECIMAL(18, 2)  NOT NULL DEFAULT 0,
    "Currency"   VARCHAR(10)     NOT NULL DEFAULT 'INR',
    "PersonName" VARCHAR(200),
    "Note"       TEXT,
    "Date"       TIMESTAMPTZ     NOT NULL,
    "CreatedAt"  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    "UpdatedAt"  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_FinanceRecords_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS "IX_FinanceRecords_UserId_Date" ON "FinanceRecords" ("UserId", "Date");

-- ── Medicines ──────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "Medicines" (
    "Id"        UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"    UUID         NOT NULL,
    "Name"      VARCHAR(200) NOT NULL DEFAULT '',
    "Dosage"    VARCHAR(100) NOT NULL DEFAULT '',
    "Time"      TEXT         NOT NULL DEFAULT '',
    "Notes"     TEXT,
    "IsActive"  BOOLEAN      NOT NULL DEFAULT TRUE,
    "CreatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_Medicines_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

-- ── EmergencyContacts ──────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "EmergencyContacts" (
    "Id"        UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"    UUID         NOT NULL,
    "Name"      VARCHAR(200) NOT NULL DEFAULT '',
    "Relation"  VARCHAR(100) NOT NULL DEFAULT '',
    "Phone"     VARCHAR(20)  NOT NULL DEFAULT '',
    "Notes"     TEXT,
    "CreatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt" TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_EmergencyContacts_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

-- ── VaultEntries ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "VaultEntries" (
    "Id"                UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"            UUID         NOT NULL,
    "Platform"          VARCHAR(200) NOT NULL DEFAULT '',
    "Username"          VARCHAR(200) NOT NULL DEFAULT '',
    "EncryptedPassword" TEXT         NOT NULL DEFAULT '',
    "Notes"             TEXT,
    "CreatedAt"         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt"         TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_VaultEntries_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

-- ── ChittiGroups ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "ChittiGroups" (
    "Id"            UUID            NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "UserId"        UUID            NOT NULL,
    "Name"          VARCHAR(200)    NOT NULL DEFAULT '',
    "TotalMembers"  INTEGER         NOT NULL DEFAULT 0,
    "MonthlyAmount" DECIMAL(18, 2)  NOT NULL DEFAULT 0,
    "StartDate"     TIMESTAMPTZ     NOT NULL,
    "EndDate"       TIMESTAMPTZ     NOT NULL,
    "MyRole"        VARCHAR(50)     NOT NULL DEFAULT 'Member',
    "CreatedAt"     TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    "UpdatedAt"     TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_ChittiGroups_Users" FOREIGN KEY ("UserId")
        REFERENCES "Users" ("Id") ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS "IX_ChittiGroups_UserId" ON "ChittiGroups" ("UserId");

-- ── ChittiMembers ───────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "ChittiMembers" (
    "Id"           UUID         NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "GroupId"      UUID         NOT NULL,
    "Name"         VARCHAR(200) NOT NULL DEFAULT '',
    "Phone"        VARCHAR(20)  NOT NULL DEFAULT '',
    "AuctionMonth" INTEGER,
    "CreatedAt"    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    "UpdatedAt"    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_ChittiMembers_Groups" FOREIGN KEY ("GroupId")
        REFERENCES "ChittiGroups" ("Id") ON DELETE CASCADE
);

-- ── ChittiPayments ──────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS "ChittiPayments" (
    "Id"          UUID            NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    "GroupId"     UUID            NOT NULL,
    "MemberId"    UUID,
    "MemberName"  VARCHAR(200)    NOT NULL DEFAULT '',
    "Month"       INTEGER         NOT NULL DEFAULT 1,
    "AmountPaid"  DECIMAL(18, 2)  NOT NULL DEFAULT 0,
    "PaidOn"      TIMESTAMPTZ     NOT NULL,
    "Notes"       TEXT,
    "CreatedAt"   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    "UpdatedAt"   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
    CONSTRAINT "FK_ChittiPayments_Groups" FOREIGN KEY ("GroupId")
        REFERENCES "ChittiGroups" ("Id") ON DELETE CASCADE
);

-- ── EF Core migration history (marks schema as already applied) ────────────
CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId"    VARCHAR(150) NOT NULL PRIMARY KEY,
    "ProductVersion" VARCHAR(32)  NOT NULL
);

INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20240101000000_InitialCreate', '8.0.0')
ON CONFLICT DO NOTHING;
