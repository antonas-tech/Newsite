#!/usr/bin/env bash
set -euo pipefail

# Digital Hustlas bootstrap installer
# Usage: bash bootstrap.sh
# After: npm i && cp .env.example .env && npm run prisma:migrate && npm run prisma:seed && npm run dev

mkdir -p prisma src src/app src/app/api src/components src/components/ui src/lib src/types src/tests public
mkdir -p src/app/\\(public\\) src/app/\\(public\\)/about src/app/\\(public\\)/projects src/app/\\(public\\)/rules src/app/\\(public\\)/faq src/app/\\(public\\)/contact
mkdir -p src/app/\\(auth\\)/login src/app/\\(auth\\)/register
mkdir -p src/app/\\(platform\\) src/app/\\(platform\\)/dashboard src/app/\\(platform\\)/rounds src/app/\\(platform\\)/rounds/\\[id\\] src/app/\\(platform\\)/submit/\\[roundId\\] src/app/\\(platform\\)/judge/\\[roundId\\] src/app/\\(platform\\)/profile src/app/\\(platform\\)/settings
mkdir -p src/app/admin src/app/admin/users src/app/admin/rounds src/app/admin/audit
mkdir -p src/app/api/auth/register src/app/api/auth/login src/app/api/auth/logout src/app/api/me
mkdir -p src/app/api/rounds src/app/api/rounds/\\[id\\] src/app/api/rounds/\\[id\\]/join src/app/api/rounds/\\[id\\]/submissions
mkdir -p src/app/api/judge/\\[roundId\\]/submissions src/app/api/judge/\\[roundId\\]/submissions/\\[submissionId\\]/score
mkdir -p src/app/api/admin/users/\\[id\\]/ban src/app/api/admin/rounds/\\[id\\]/kick src/app/api/admin/audit
mkdir -p src/app/api/files/\\[submissionId\\]

cat > package.json <<'EOF'
{
  "name": "digital-hustlas",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "prisma generate && next build",
    "start": "next start -p 3000",
    "lint": "next lint",
    "prisma:generate": "prisma generate",
    "prisma:migrate": "prisma migrate dev --name init",
    "prisma:deploy": "prisma migrate deploy",
    "prisma:studio": "prisma studio",
    "prisma:seed": "tsx prisma/seed.ts",
    "test": "vitest run"
  },
  "dependencies": {
    "@prisma/client": "^5.9.0",
    "bcrypt": "^5.1.1",
    "framer-motion": "^11.0.3",
    "next": "^14.1.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "zod": "^3.22.4"
  },
  "devDependencies": {
    "@types/bcrypt": "^5.0.2",
    "@types/node": "^20.11.5",
    "@types/react": "^18.2.48",
    "@types/react-dom": "^18.2.18",
    "autoprefixer": "^10.4.17",
    "postcss": "^8.4.33",
    "prisma": "^5.9.0",
    "tailwindcss": "^3.4.1",
    "tsx": "^4.7.0",
    "typescript": "^5.3.3",
    "vitest": "^2.1.9"
  }
}
EOF

cat > .env.example <<'EOF'
# Database
DATABASE_URL="postgresql://USER:PASSWORD@HOST:5432/digital_hustlas?schema=public"

# Auth
AUTH_SECRET="change-me-min-32-chars"
SESSION_EXPIRY_HOURS=168

# DEV-only: admin/admin -> ADMIN (disable in prod)
DISABLE_DEFAULT_ADMIN=false

NODE_ENV=development
NEXT_PUBLIC_APP_URL="http://localhost:3000"

# Upload limits
MAX_FILE_SIZE_MB=50

# Optional (not enforced in this MVP)
REQUIRE_EMAIL_VERIFICATION=false
EOF

cat > .gitignore <<'EOF'
node_modules
.next
.env
uploads
*.log
.DS_Store
EOF

cat > next.config.js <<'EOF'
/** @type {import('next').NextConfig} */
const nextConfig = {
  experimental: {
    serverActions: { bodySizeLimit: '60mb' }
  }
};
module.exports = nextConfig;
EOF

cat > tsconfig.json <<'EOF'
{
  "compilerOptions": {
    "target": "ES2019",
    "lib": ["dom", "dom.iterable", "esnext"],
    "strict": true,
    "noEmit": true,
    "skipLibCheck": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "jsx": "preserve",
    "incremental": true,
    "esModuleInterop": true,
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["next-env.d.ts", "**/*.ts", "**/*.tsx", ".next/types/**/*.ts"]
}
EOF

cat > next-env.d.ts <<'EOF'
/// <reference types="next" />
/// <reference types="next/image-types/global" />
/// <reference types="next/navigation-types/compat/navigation" />
EOF

cat > postcss.config.js <<'EOF'
module.exports = {
  plugins: { tailwindcss: {}, autoprefixer: {} }
};
EOF

cat > tailwind.config.ts <<'EOF'
import type { Config } from "tailwindcss";

export default {
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        bg: {
          primary: "#0a0a0a",
          secondary: "#141414",
          elevated: "#1a1a1a"
        },
        accent: {
          lime: "#c4ff61",
          blue: "#00d9ff"
        },
        text: {
          primary: "#ffffff",
          secondary: "#a0a0a0"
        },
        border: "rgba(255,255,255,0.12)"
      }
    }
  },
  plugins: []
} satisfies Config;
EOF

cat > src/app/globals.css <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

:root {
  --bg-primary: #0a0a0a;
  --bg-secondary: #141414;
  --bg-elevated: #1a1a1a;
  --accent-lime: #c4ff61;
  --accent-blue: #00d9ff;
  --text-primary: #ffffff;
  --text-secondary: #a0a0a0;
  --border: rgba(255,255,255,0.12);
}

* { box-sizing: border-box; }
html, body { height: 100%; }
body {
  margin: 0;
  font-family: ui-sans-serif, system-ui, -apple-system, Segoe UI, Roboto, Helvetica, Arial;
  background: var(--bg-primary);
  color: var(--text-primary);
}

@layer components {
  .glass {
    background: rgba(26, 26, 26, 0.55);
    backdrop-filter: blur(18px);
    border: 1px solid var(--border);
  }
  .card { @apply glass rounded-2xl p-6; }
  .btn-primary {
    @apply px-6 py-3 rounded-lg font-semibold bg-accent-lime text-black transition-transform hover:scale-[1.02] active:scale-[0.99];
  }
  .btn-secondary {
    @apply px-6 py-3 rounded-lg font-semibold bg-bg-elevated text-white border border-border transition-colors hover:border-accent-lime/50;
  }
  .input {
    @apply w-full px-4 py-3 rounded-lg bg-bg-elevated border border-border text-white placeholder:text-text-secondary focus:outline-none focus:border-accent-lime;
  }
}
EOF

cat > prisma/schema.prisma <<'EOF'
generator client { provider = "prisma-client-js" }
datasource db { provider = "postgresql" url = env("DATABASE_URL") }

enum Role { GUEST USER JUDGE ADMIN }
enum RoundStatus { DRAFT ACTIVE SUBMISSION_CLOSED JUDGING RESULTS_PUBLISHED ARCHIVED }
enum RoundVisibility { PUBLIC UNLISTED PRIVATE }
enum SubmissionStatus { OK FLAGGED DISQUALIFIED }
enum ReportStatus { PENDING REVIEWED RESOLVED DISMISSED }

model User {
  id           String   @id @default(cuid())
  email        String   @unique
  username     String   @unique
  passwordHash String
  role         Role     @default(USER)
  createdAt    DateTime @default(now())
  lastLoginAt  DateTime?
  bannedUntil  DateTime?
  banReason    String?

  sessions Session[]
  createdRounds Round[] @relation("RoundCreator")
  participants Participant[]
  submissions Submission[]
  judgeAssignments JudgeAssignment[]
  scores Score[]
  auditLogs AuditLog[]
  @@index([username])
  @@index([email])
}

model Session {
  id        String   @id @default(cuid())
  userId    String
  token     String   @unique
  expiresAt DateTime
  createdAt DateTime @default(now())
  user User @relation(fields: [userId], references: [id], onDelete: Cascade)
  @@index([userId])
  @@index([expiresAt])
}

model Round {
  id              String          @id @default(cuid())
  slug            String          @unique
  title           String
  description     String          @db.Text
  status          RoundStatus     @default(DRAFT)
  visibility      RoundVisibility @default(PUBLIC)
  startAt         DateTime
  submitEndAt     DateTime
  judgeEndAt      DateTime
  resultsAt       DateTime?
  maxParticipants Int?
  streamUrl       String?
  createdAt       DateTime        @default(now())
  updatedAt       DateTime        @updatedAt
  createdById     String

  createdBy   User @relation("RoundCreator", fields: [createdById], references: [id])
  rules       RoundRules?
  participants Participant[]
  submissions  Submission[]
  judges       JudgeAssignment[]
  criteria     JudgingCriteria[]
  @@index([status])
  @@index([visibility])
}

model RoundRules {
  id                     String   @id @default(cuid())
  roundId                String   @unique
  rulesMarkdown          String   @db.Text
  allowedFormats         String[]
  maxFileSizeMb          Int      @default(50)
  allowReplaceSubmission Boolean  @default(true)
  requireOriginalOnly    Boolean  @default(true)
  round Round @relation(fields: [roundId], references: [id], onDelete: Cascade)
}

model Participant {
  id         String   @id @default(cuid())
  roundId    String
  userId     String
  joinedAt   DateTime @default(now())
  kickedAt   DateTime?
  kickReason String?
  round Round @relation(fields: [roundId], references: [id], onDelete: Cascade)
  user  User  @relation(fields: [userId], references: [id], onDelete: Cascade)
  @@unique([roundId, userId])
  @@index([roundId])
  @@index([userId])
}

model Submission {
  id           String           @id @default(cuid())
  roundId      String
  userId       String
  filePath     String
  originalName String
  mimeType     String
  sizeBytes    Int
  durationSec  Float?
  bpm          Int?
  key          String?
  daw          String?
  status       SubmissionStatus @default(OK)
  createdAt    DateTime         @default(now())
  updatedAt    DateTime         @updatedAt

  round Round @relation(fields: [roundId], references: [id], onDelete: Cascade)
  user  User  @relation(fields: [userId], references: [id], onDelete: Cascade)
  scores Score[]
  @@unique([roundId, userId])
  @@index([roundId])
  @@index([userId])
  @@index([status])
}

model JudgeAssignment {
  id         String   @id @default(cuid())
  roundId    String
  userId     String
  assignedAt DateTime @default(now())
  round Round @relation(fields: [roundId], references: [id], onDelete: Cascade)
  user  User  @relation(fields: [userId], references: [id], onDelete: Cascade)
  @@unique([roundId, userId])
  @@index([roundId])
  @@index([userId])
}

model JudgingCriteria {
  id       String @id @default(cuid())
  roundId  String
  name     String
  weight   Float  @default(1.0)
  maxScore Int    @default(10)
  order    Int    @default(0)
  round Round @relation(fields: [roundId], references: [id], onDelete: Cascade)
  @@index([roundId])
}

model Score {
  id            String   @id @default(cuid())
  submissionId  String
  judgeId       String
  criteriaJson  String   @db.Text
  totalScore    Float
  publicComment String?  @db.Text
  privateNote   String?  @db.Text
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt
  submission Submission @relation(fields: [submissionId], references: [id], onDelete: Cascade)
  judge User @relation(fields: [judgeId], references: [id], onDelete: Cascade)
  @@unique([submissionId, judgeId])
  @@index([judgeId])
}

model AuditLog {
  id           String   @id @default(cuid())
  actorUserId  String
  action       String
  targetType   String
  targetId     String
  metadataJson String   @db.Text
  createdAt    DateTime @default(now())
  actor User @relation(fields: [actorUserId], references: [id], onDelete: Cascade)
  @@index([createdAt])
  @@index([actorUserId])
}
EOF

cat > prisma/seed.ts <<'EOF'
import { PrismaClient, Role, RoundStatus, RoundVisibility } from "@prisma/client";
import bcrypt from "bcrypt";

const prisma = new PrismaClient();

async function main() {
  const adminHash = await bcrypt.hash("admin", 10);
  const passHash = await bcrypt.hash("password", 10);

  const admin = await prisma.user.upsert({
    where: { username: "admin" },
    update: { role: Role.ADMIN },
    create: { username: "admin", email: "admin@digitalhustlas.dev", passwordHash: adminHash, role: Role.ADMIN }
  });

  const judge1 = await prisma.user.upsert({
    where: { username: "judge_audio" },
    update: { role: Role.JUDGE },
    create: { username: "judge_audio", email: "judge_audio@digitalhustlas.dev", passwordHash: passHash, role: Role.JUDGE }
  });

  const judge2 = await prisma.user.upsert({
    where: { username: "judge_beats" },
    update: { role: Role.JUDGE },
    create: { username: "judge_beats", email: "judge_beats@digitalhustlas.dev", passwordHash: passHash, role: Role.JUDGE }
  });

  const users = [];
  for (let i = 1; i <= 10; i++) {
    users.push(await prisma.user.upsert({
      where: { username: `producer_${i}` },
      update: {},
      create: { username: `producer_${i}`, email: `producer_${i}@digitalhustlas.dev`, passwordHash: passHash, role: Role.USER }
    }));
  }

  const now = new Date();
  const active = await prisma.round.create({
     {
      slug: "speed-round-31m",
      title: "Speed Round: 31 Minutes",
      description: "Собери бит за 31 минуту: таймер в голове, чистый фокус, дерзкий саунд. Судьи смотрят на кач, звук, идею и структуру.",
      status: RoundStatus.ACTIVE,
      visibility: RoundVisibility.PUBLIC,
      startAt: new Date(now.getTime() - 24*3600*1000),
      submitEndAt: new Date(now.getTime() + 5*24*3600*1000),
      judgeEndAt: new Date(now.getTime() + 9*24*3600*1000),
      resultsAt: new Date(now.getTime() + 10*24*3600*1000),
      maxParticipants: 50,
      streamUrl: "https://twitch.tv/digitalhustlas",
      createdById: admin.id,
      rules: { create: {
        rulesMarkdown: [
          "## Правила",
          "- Авторство твоё. Плагиат/перезалив чужого = дисквал + бан.",
          "- Дедлайны железные.",
          "- Уважение к участникам и судьям — без токсика.",
          "- Форматы: WAV/MP3/AIFF."
        ].join("\n"),
        allowedFormats: ["wav","mp3","aiff"],
        maxFileSizeMb: 50,
        allowReplaceSubmission: true,
        requireOriginalOnly: true
      }},
      criteria: { create: [
        { name: "Groove / кач", weight: 1.2, maxScore: 10, order: 1 },
        { name: "Sound / сведение", weight: 1.0, maxScore: 10, order: 2 },
        { name: "Creativity / идея", weight: 1.5, maxScore: 10, order: 3 },
        { name: "Arrangement / структура", weight: 1.0, maxScore: 10, order: 4 }
      ]},
      judges: { create: [{ userId: judge1.id }, { userId: judge2.id }] }
    }
  });

  for (const u of users.slice(0, 8)) {
    await prisma.participant.create({  { roundId: active.id, userId: u.id } });
  }

  const judging = await prisma.round.create({
     {
      slug: "winter-tournament-2026",
      title: "Winter Tournament 2026",
      description: "Турнирный режим: выше ставки, жёстче отбор, чище звук. Судейское окно открыто.",
      status: RoundStatus.JUDGING,
      visibility: RoundVisibility.PUBLIC,
      startAt: new Date(now.getTime() - 20*24*3600*1000),
      submitEndAt: new Date(now.getTime() - 2*24*3600*1000),
      judgeEndAt: new Date(now.getTime() + 2*24*3600*1000),
      resultsAt: new Date(now.getTime() + 3*24*3600*1000),
      maxParticipants: 100,
      createdById: admin.id,
      rules: { create: {
        rulesMarkdown: "## Правила\n- 1 сабмит.\n- Только оригинальная работа.\n- Любой темп/тональность, но без читов.",
        allowedFormats: ["wav","mp3","aiff"],
        maxFileSizeMb: 100,
        allowReplaceSubmission: false,
        requireOriginalOnly: true
      }},
      criteria: { create: [
        { name: "Impact", weight: 2.0, maxScore: 10, order: 1 },
        { name: "Technical", weight: 1.5, maxScore: 10, order: 2 },
        { name: "Innovation", weight: 1.8, maxScore: 10, order: 3 },
        { name: "Musicality", weight: 1.3, maxScore: 10, order: 4 }
      ]},
      judges: { create: [{ userId: judge1.id }, { userId: judge2.id }] }
    }
  });

  for (const u of users.slice(0, 6)) {
    await prisma.participant.create({  { roundId: judging.id, userId: u.id } });
  }

  console.log("Seed done.");
  console.log("Accounts:");
  console.log("  admin/admin (DEV, if DISABLE_DEFAULT_ADMIN=false)");
  console.log("  judge_audio/password");
  console.log("  producer_1/password");
}

main().finally(async () => prisma.$disconnect());
EOF

cat > src/lib/db.ts <<'EOF'
import { PrismaClient } from "@prisma/client";

const globalForPrisma = global as unknown as { prisma?: PrismaClient };

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient({
    log: process.env.NODE_ENV === "development" ? ["error", "warn"] : ["error"]
  });

if (process.env.NODE_ENV !== "production") globalForPrisma.prisma = prisma;
EOF

cat > src/lib/rbac.ts <<'EOF'
import { Role } from "@prisma/client";

export const PERMS = {
  VIEW_PUBLIC: [Role.GUEST, Role.USER, Role.JUDGE, Role.ADMIN],
  AUTH: [Role.USER, Role.JUDGE, Role.ADMIN],
  JUDGE_PANEL: [Role.JUDGE, Role.ADMIN],
  ADMIN: [Role.ADMIN]
} as const;

export function hasRole(role: Role | undefined | null, allowed: readonly Role[]) {
  if (!role) return false;
  return allowed.includes(role);
}
EOF

cat > src/lib/scoring.ts <<'EOF'
import { JudgingCriteria } from "@prisma/client";

export function calculateTotalScore(scores: Record<string, number>, criteria: JudgingCriteria[]) {
  let total = 0;
  for (const c of criteria) {
    const s = scores[c.id] ?? 0;
    total += s * c.weight;
  }
  return Math.round(total * 100) / 100;
}

export function tieBreak(a: { creativity?: number; sound?: number; createdAt: Date },
                        b: { creativity?: number; sound?: number; createdAt: Date }) {
  if ((b.creativity ?? 0) !== (a.creativity ?? 0)) return (b.creativity ?? 0) - (a.creativity ?? 0);
  if ((b.sound ?? 0) !== (a.sound ?? 0)) return (b.sound ?? 0) - (a.sound ?? 0);
  return a.createdAt.getTime() - b.createdAt.getTime();
}
EOF

cat > src/lib/audit.ts <<'EOF'
import { prisma } from "@/lib/db";

export async function audit(actorUserId: string, action: string, targetType: string, targetId: string, meta Record<string, any> = {}) {
  await prisma.auditLog.create({
     {
      actorUserId,
      action,
      targetType,
      targetId,
      metadataJson: JSON.stringify(metadata)
    }
  });
}
EOF

cat > src/lib/rateLimit.ts <<'EOF'
const buckets = new Map<string, { count: number; resetAt: number }>();

export function rateLimit(key: string, limit: number, windowMs: number) {
  const now = Date.now();
  const b = buckets.get(key);
  if (!b || b.resetAt < now) {
    buckets.set(key, { count: 1, resetAt: now + windowMs });
    return { ok: true };
  }
  if (b.count >= limit) return { ok: false, retryAt: b.resetAt };
  b.count += 1;
  return { ok: true };
}
EOF

cat > src/lib/auth.ts <<'EOF'
import { cookies } from "next/headers";
import { prisma } from "@/lib/db";
import bcrypt from "bcrypt";
import crypto from "crypto";
import { Role } from "@prisma/client";

const COOKIE = "dh_session";

export type SessionUser = { id: string; username: string; email: string; role: Role };

function expiryHours() {
  return parseInt(process.env.SESSION_EXPIRY_HOURS || "168", 10);
}

export async function hashPassword(pw: string) {
  return bcrypt.hash(pw, 10);
}
export async function verifyPassword(pw: string, hash: string) {
  return bcrypt.compare(pw, hash);
}

export async function createSession(userId: string) {
  const token = crypto.randomBytes(32).toString("hex");
  const expiresAt = new Date(Date.now() + expiryHours() * 3600 * 1000);
  await prisma.session.create({  { userId, token, expiresAt } });
  return token;
}

export function setSessionCookie(token: string) {
  cookies().set(COOKIE, token, {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax",
    path: "/",
    maxAge: expiryHours() * 3600
  });
}

export function clearSessionCookie() {
  cookies().delete(COOKIE);
}

export async function getSession(): Promise<SessionUser | null> {
  const token = cookies().get(COOKIE)?.value;
  if (!token) return null;

  const session = await prisma.session.findUnique({ where: { token }, include: { user: true } });
  if (!session) return null;
  if (session.expiresAt < new Date()) {
    await prisma.session.delete({ where: { id: session.id } }).catch(() => {});
    return null;
  }

  return { id: session.user.id, username: session.user.username, email: session.user.email, role: session.user.role };
}

export async function deleteSessionByToken(token: string) {
  await prisma.session.deleteMany({ where: { token } });
}

export async function invalidateUserSessions(userId: string) {
  await prisma.session.deleteMany({ where: { userId } });
}
EOF

cat > src/types/index.ts <<'EOF'
export type ApiOk<T> = { success: true;  T };
export type ApiErr = { success: false; error: string };
export type ApiRes<T> = ApiOk<T> | ApiErr;
EOF

cat > src/components/ui/Button.tsx <<'EOF'
"use client";
import { motion } from "framer-motion";
import { ButtonHTMLAttributes } from "react";

export default function Button(props: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "primary" | "secondary" | "danger" }) {
  const { variant = "primary", className = "", ...rest } = props;
  const base = "px-6 py-3 rounded-lg font-semibold transition-transform disabled:opacity-50 disabled:cursor-not-allowed";
  const v =
    variant === "primary" ? "bg-accent-lime text-black hover:scale-[1.02] active:scale-[0.99]" :
    variant === "secondary" ? "bg-bg-elevated text-white border border-border hover:border-accent-lime/60" :
    "bg-red-600 text-white hover:scale-[1.02]";
  return (
    <motion.button whileTap={{ scale: 0.99 }} className={`${base} ${v} ${className}`} {...rest} />
  );
}
EOF

cat > src/components/ui/Input.tsx <<'EOF'
"use client";
import { InputHTMLAttributes } from "react";

export default function Input(props: InputHTMLAttributes<HTMLInputElement> & { label?: string; error?: string }) {
  const { label, error, className = "", ...rest } = props;
  return (
    <label className="block w-full">
      {label && <div className="mb-2 text-sm text-text-secondary">{label}</div>}
      <input className={`input ${error ? "border-red-500" : ""} ${className}`} {...rest} />
      {error && <div className="mt-1 text-sm text-red-400">{error}</div>}
    </label>
  );
}
EOF

cat > src/components/Header.tsx <<'EOF'
"use client";
import Link from "next/link";
import { usePathname } from "next/navigation";

export default function Header({ user }: { user: { username: string; role: string } | null }) {
  const p = usePathname();
  const a = (href: string) => (p === href ? "text-accent-lime" : "text-text-secondary hover:text-white");
  return (
    <header className="fixed top-0 left-0 right-0 z-50 glass">
      <div className="max-w-6xl mx-auto px-6 py-4 flex items-center justify-between">
        <Link href="/" className="text-xl font-bold">
          <span className="text-accent-lime">Digital</span> Hustlas
        </Link>
        <nav className="hidden md:flex gap-6">
          <Link className={a("/about")} href="/about">About</Link>
          <Link className={a("/projects")} href="/projects">Projects</Link>
          <Link className={a("/rules")} href="/rules">Rules</Link>
          <Link className={a("/faq")} href="/faq">FAQ</Link>
        </nav>
        <div className="flex items-center gap-4">
          {user ? (
            <>
              <Link className="text-white hover:text-accent-lime" href="/dashboard">Dashboard</Link>
              {user.role === "ADMIN" && <Link className="text-red-300 hover:text-red-200" href="/admin">Admin</Link>}
              <span className="text-text-secondary">@{user.username}</span>
            </>
          ) : (
            <>
              <Link className="text-white hover:text-accent-lime" href="/login">Login</Link>
              <Link className="btn-primary" href="/register">Регистрация</Link>
            </>
          )}
        </div>
      </div>
    </header>
  );
}
EOF

cat > src/app/layout.tsx <<'EOF'
import "./globals.css";
import Header from "@/components/Header";
import { getSession } from "@/lib/auth";

export const metadata = {
  title: "Digital Hustlas",
  description: "Digital Hustlas — медиа-платформа/комьюнити для продюсеров и слушателей."
};

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const user = await getSession();
  return (
    <html lang="ru">
      <body>
        <Header user={user ? { username: user.username, role: user.role } : null} />
        <main className="pt-20">{children}</main>
      </body>
    </html>
  );
}
EOF

cat > src/app/page.tsx <<'EOF'
"use client";
import { motion } from "framer-motion";
import Link from "next/link";

const Section = ({ title, children }: any) => (
  <section className="py-20">
    <div className="max-w-6xl mx-auto px-6">
      <h2 className="text-3xl md:text-4xl font-bold mb-8">{title}</h2>
      {children}
    </div>
  </section>
);

export default function Home() {
  return (
    <div>
      <section className="min-h-[85vh] flex items-center">
        <div className="max-w-6xl mx-auto px-6 w-full">
          <motion.h1 initial={{opacity:0,y:16}} animate={{opacity:1,y:0}} className="text-5xl md:text-7xl font-bold leading-tight">
            Digital <span className="text-accent-lime">Hustlas</span>
          </motion.h1>
          <motion.p initial={{opacity:0,y:16}} animate={{opacity:1,y:0}} transition={{delay:.1}} className="mt-6 text-xl text-text-secondary max-w-2xl">
            Платформа, где продюсеры заходят в раунды, сдают работы, получают честное судейство и забирают место в лидерборде.
            Вайб: дерзко, премиально, технологично — без лишнего шума.
          </motion.p>
          <div className="mt-10 flex gap-3 flex-wrap">
            <Link className="btn-primary" href="/register">Регистрация</Link>
            <Link className="btn-secondary" href="/projects">Активные раунды</Link>
          </div>
          <div className="mt-10 grid md:grid-cols-3 gap-4">
            {[
              ["01", "Join", "Выбираешь раунд, принимаешь правила, заходишь в игру."],
              ["02", "Submit", "Заливаешь аудио до дедлайна. Можно заменить — если раунд разрешает."],
              ["03", "Results", "Судьи ставят баллы по критериям. Публикуем результаты и статистику."]
            ].map(([n,t,d]) => (
              <div key={n} className="card">
                <div className="text-accent-lime/70 font-mono">{n}</div>
                <div className="mt-2 text-xl font-semibold">{t}</div>
                <div className="mt-2 text-text-secondary">{d}</div>
              </div>
            ))}
          </div>
        </div>
      </section>

      <Section title={<><span className="text-accent-lime">Что это</span> такое</>}>
        <div className="text-text-secondary space-y-4">
          <p>Digital Hustlas — это комьюнити-площадка, где музыка живёт как спорт: есть раунды, правила, дедлайны и судьи.</p>
          <p>Мы не делаем “еще один чат”. Мы собираем место, где результат измерим: баллы, таблицы, статистика, репутация.</p>
          <p>Если ты слушатель — ты видишь турниры и итоги. Если ты продюсер — ты играешь по-взрослому.</p>
        </div>
      </Section>

      <Section title="Как участвовать">
        <ol className="list-decimal ml-6 text-text-secondary space-y-2">
          <li>Регистрируешься и заполняешь профиль.</li>
          <li>Выбираешь раунд и нажимаешь Join.</li>
          <li>Сдаёшь работу до конца окна сабмита.</li>
          <li>Ждёшь судейство и публикацию результатов.</li>
          <li>Разбираешь фидбек, растёшь и забираешь следующий раунд.</li>
        </ol>
      </Section>

      <Section title="Форматы">
        <div className="grid md:grid-cols-3 gap-4">
          <div className="card"><div className="font-semibold">Speed rounds</div><div className="text-text-secondary mt-2">15/31 минут — таймер и давление. Быстрый скилл-чек.</div></div>
          <div className="card"><div className="font-semibold">Tournament</div><div className="text-text-secondary mt-2">Квалификация + плей-офф. Статусная сетка и итоговый рейтинг.</div></div>
          <div className="card"><div className="font-semibold">Эфиры</div><div className="text-text-secondary mt-2">Стрим-ссылки у раунда, разбор работ, хайлайты победителей.</div></div>
        </div>
      </Section>

      <Section title="FAQ">
        <div className="grid md:grid-cols-2 gap-4 text-text-secondary">
          <div className="card"><div className="font-semibold text-white">Можно ли заменить сабмит?</div><div className="mt-2">Если раунд разрешает — да, до дедлайна.</div></div>
          <div className="card"><div className="font-semibold text-white">Как стать судьёй?</div><div className="mt-2">Роль JUDGE выдаёт админ по приглашению.</div></div>
        </div>
      </Section>
    </div>
  );
}
EOF

# Public pages (simple)
for p in about projects rules faq contact; do
cat > "src/app/(public)/$p/page.tsx" <<EOF
export default function Page() {
  return (
    <div className="max-w-6xl mx-auto px-6 py-16">
      <h1 className="text-4xl font-bold mb-6">${p^}</h1>
      <div className="text-text-secondary">
        <p>Страница "${p}" — часть маркетинга Digital Hustlas. В этом MVP тут базовый контент.</p>
      </div>
    </div>
  );
}
EOF
done

cat > src/app/\\(auth\\)/login/page.tsx <<'EOF'
"use client";
import { useState } from "react";
import Input from "@/components/ui/Input";
import Button from "@/components/ui/Button";
import { useRouter } from "next/navigation";

export default function Login() {
  const [username, setU] = useState("admin");
  const [password, setP] = useState("admin");
  const [err, setErr] = useState<string | null>(null);
  const r = useRouter();

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setErr(null);
    const res = await fetch("/api/auth/login", {
      method: "POST",
      headers: {"content-type":"application/json"},
      body: JSON.stringify({ username, password })
    });
    const j = await res.json();
    if (!j.success) return setErr(j.error || "Login failed");
    r.push("/dashboard");
  }

  return (
    <div className="max-w-md mx-auto px-6 py-16">
      <h1 className="text-4xl font-bold mb-6">Login</h1>
      <form className="space-y-4" onSubmit={onSubmit}>
        <Input label="Username" value={username} onChange={e=>setU(e.target.value)} />
        <Input label="Password" type="password" value={password} onChange={e=>setP(e.target.value)} />
        {err && <div className="text-red-400">{err}</div>}
        <Button type="submit">Войти</Button>
      </form>
      <div className="mt-6 text-text-secondary">Нет аккаунта? <a className="text-accent-lime" href="/register">Регистрация</a></div>
    </div>
  );
}
EOF

cat > src/app/\\(auth\\)/register/page.tsx <<'EOF'
"use client";
import { useState } from "react";
import Input from "@/components/ui/Input";
import Button from "@/components/ui/Button";
import { useRouter } from "next/navigation";

export default function Register() {
  const [username, setU] = useState("");
  const [email, setE] = useState("");
  const [password, setP] = useState("");
  const [err, setErr] = useState<string | null>(null);
  const r = useRouter();

  async function onSubmit(e: React.FormEvent) {
    e.preventDefault();
    setErr(null);
    const res = await fetch("/api/auth/register", {
      method: "POST",
      headers: {"content-type":"application/json"},
      body: JSON.stringify({ username, email, password })
    });
    const j = await res.json();
    if (!j.success) return setErr(j.error || "Register failed");
    r.push("/dashboard");
  }

  return (
    <div className="max-w-md mx-auto px-6 py-16">
      <h1 className="text-4xl font-bold mb-6">Регистрация</h1>
      <form className="space-y-4" onSubmit={onSubmit}>
        <Input label="Username" value={username} onChange={e=>setU(e.target.value)} placeholder="producer_king" />
        <Input label="Email" value={email} onChange={e=>setE(e.target.value)} placeholder="you@mail.com" />
        <Input label="Password (min 8)" type="password" value={password} onChange={e=>setP(e.target.value)} />
        {err && <div className="text-red-400">{err}</div>}
        <Button type="submit">Создать аккаунт</Button>
      </form>
      <div className="mt-6 text-text-secondary">Уже есть аккаунт? <a className="text-accent-lime" href="/login">Login</a></div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/layout.tsx <<'EOF'
import { getSession } from "@/lib/auth";
import { redirect } from "next/navigation";

export default async function PlatformLayout({ children }: { children: React.ReactNode }) {
  const u = await getSession();
  if (!u) redirect("/login");
  return <div className="max-w-6xl mx-auto px-6 py-10">{children}</div>;
}
EOF

cat > src/app/\\(platform\\)/dashboard/page.tsx <<'EOF'
import Link from "next/link";
import { getSession } from "@/lib/auth";

export default async function Dashboard() {
  const u = await getSession();
  return (
    <div>
      <h1 className="text-4xl font-bold">Dashboard</h1>
      <p className="mt-3 text-text-secondary">Привет, @{u?.username}. Роль: {u?.role}</p>
      <div className="mt-8 grid md:grid-cols-3 gap-4">
        <Link className="card hover:border-accent-lime/40" href="/rounds">
          <div className="text-xl font-semibold">Rounds</div>
          <div className="text-text-secondary mt-2">Список раундов, статусы, join.</div>
        </Link>
        <Link className="card hover:border-accent-lime/40" href="/profile">
          <div className="text-xl font-semibold">Profile</div>
          <div className="text-text-secondary mt-2">Профиль и статистика (MVP).</div>
        </Link>
        <form action="/api/auth/logout" method="post" className="card">
          <div className="text-xl font-semibold">Logout</div>
          <button className="mt-4 btn-secondary" type="submit">Выйти</button>
        </form>
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/rounds/page.tsx <<'EOF'
import Link from "next/link";
import { prisma } from "@/lib/db";

export default async function Rounds() {
  const rounds = await prisma.round.findMany({
    orderBy: { startAt: "desc" },
    include: { _count: { select: { participants: true, submissions: true } } }
  });

  return (
    <div>
      <h1 className="text-4xl font-bold">Rounds</h1>
      <p className="mt-3 text-text-secondary">Здесь ты входишь в раунд и сдаёшь работу.</p>
      <div className="mt-8 grid md:grid-cols-2 gap-4">
        {rounds.map(r => (
          <Link key={r.id} href={`/rounds/${r.id}`} className="card hover:border-accent-lime/40">
            <div className="flex justify-between gap-4">
              <div className="text-xl font-semibold">{r.title}</div>
              <div className="text-sm text-text-secondary">{r.status}</div>
            </div>
            <div className="mt-2 text-text-secondary line-clamp-3">{r.description}</div>
            <div className="mt-4 text-sm text-text-secondary">
              Participants: {r._count.participants} • Submissions: {r._count.submissions}
            </div>
          </Link>
        ))}
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/rounds/\\[id\\]/page.tsx <<'EOF'
import Link from "next/link";
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";

export default async function RoundPage({ params }: { params: { id: string } }) {
  const u = await getSession();
  const r = await prisma.round.findUnique({
    where: { id: params.id },
    include: {
      rules: true,
      criteria: { orderBy: { order: "asc" } },
      _count: { select: { participants: true, submissions: true } }
    }
  });
  if (!r) return <div className="py-16">Not found</div>;

  const p = await prisma.participant.findUnique({ where: { roundId_userId: { roundId: r.id, userId: u!.id } } }).catch(()=>null);
  const joined = !!p && !p.kickedAt;

  return (
    <div>
      <div className="flex items-start justify-between gap-4">
        <div>
          <h1 className="text-4xl font-bold">{r.title}</h1>
          <div className="mt-2 text-text-secondary">{r.description}</div>
          <div className="mt-4 text-sm text-text-secondary">Status: {r.status} • Visibility: {r.visibility}</div>
          <div className="mt-1 text-sm text-text-secondary">Participants: {r._count.participants} • Submissions: {r._count.submissions}</div>
        </div>
        <form action={`/api/rounds/${r.id}/join`} method="post" className="min-w-[220px]">
          <button className="btn-primary w-full" type="submit" disabled={joined}> {joined ? "Joined" : "Join round"} </button>
          <div className="mt-2 text-xs text-text-secondary">Join фиксируется, kick/ban виден в профиле.</div>
        </form>
      </div>

      <div className="mt-10 grid md:grid-cols-2 gap-4">
        <div className="card">
          <div className="text-xl font-semibold">Rules</div>
          <pre className="mt-3 text-text-secondary whitespace-pre-wrap">{r.rules?.rulesMarkdown ?? "—"}</pre>
        </div>
        <div className="card">
          <div className="text-xl font-semibold">Criteria</div>
          <div className="mt-3 space-y-2 text-text-secondary">
            {r.criteria.map(c => (
              <div key={c.id} className="flex justify-between">
                <span>{c.name}</span>
                <span className="font-mono">w={c.weight}</span>
              </div>
            ))}
          </div>
        </div>
      </div>

      <div className="mt-6 flex gap-3 flex-wrap">
        <Link className="btn-secondary" href={`/submit/${r.id}`}>Submit</Link>
        <Link className="btn-secondary" href={`/judge/${r.id}`}>Judge panel</Link>
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/submit/\\[roundId\\]/page.tsx <<'EOF'
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";

export default async function Submit({ params }: { params: { roundId: string } }) {
  const u = await getSession();
  const round = await prisma.round.findUnique({ where: { id: params.roundId }, include: { rules: true } });
  if (!round) return <div className="py-16">Not found</div>;

  const participant = await prisma.participant.findUnique({ where: { roundId_userId: { roundId: round.id, userId: u!.id } } }).catch(()=>null);
  const joined = !!participant && !participant.kickedAt;

  return (
    <div>
      <h1 className="text-4xl font-bold">Submit</h1>
      <p className="mt-3 text-text-secondary">Раунд: {round.title}</p>
      {!joined && <div className="mt-6 card text-red-200">Сначала Join round.</div>}

      <div className="mt-6 card">
        <div className="text-xl font-semibold">Upload audio</div>
        <form className="mt-4 space-y-3" action={`/api/rounds/${round.id}/submissions`} method="post" encType="multipart/form-data">
          <input className="input" name="bpm" placeholder="BPM (optional)" />
          <input className="input" name="key" placeholder="Key (optional, e.g. Am)" />
          <input className="input" name="daw" placeholder="DAW (optional)" />
          <input className="text-text-secondary" type="file" name="file" accept=".wav,.mp3,.aiff,audio/*" required />
          <button className="btn-primary" type="submit" disabled={!joined}>Upload</button>
          <div className="text-xs text-text-secondary">Лимит и форматы берутся из rules (MVP проверка: MIME+size).</div>
        </form>
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/judge/\\[roundId\\]/page.tsx <<'EOF'
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";

export default async function JudgePanel({ params }: { params: { roundId: string } }) {
  const u = await getSession();
  const assigned = await prisma.judgeAssignment.findUnique({ where: { roundId_userId: { roundId: params.roundId, userId: u!.id } } }).catch(()=>null);
  if (u?.role !== "ADMIN" && !assigned) return <div className="py-16">No access (not a judge for this round).</div>;

  const round = await prisma.round.findUnique({ where: { id: params.roundId }, include: { criteria: { orderBy: { order: "asc" } } } });
  if (!round) return <div className="py-16">Not found</div>;

  const subs = await prisma.submission.findMany({ where: { roundId: round.id }, include: { user: true, scores: true }, orderBy: { createdAt: "asc" } });

  return (
    <div>
      <h1 className="text-4xl font-bold">Judge panel</h1>
      <p className="mt-3 text-text-secondary">Раунд: {round.title}</p>

      <div className="mt-8 space-y-4">
        {subs.length === 0 && <div className="card text-text-secondary">Пока нет работ.</div>}
        {subs.map(s => (
          <div key={s.id} className="card">
            <div className="flex justify-between gap-4">
              <div className="font-semibold">@{s.user.username}</div>
              <div className="text-sm text-text-secondary">status: {s.status}</div>
            </div>
            <div className="mt-3">
              <audio controls src={`/api/files/${s.id}`} />
            </div>

            <form className="mt-4 grid md:grid-cols-2 gap-3" action={`/api/judge/${round.id}/submissions/${s.id}/score`} method="post">
              {round.criteria.map(c => (
                <label key={c.id} className="block">
                  <div className="text-sm text-text-secondary">{c.name} (0-{c.maxScore})</div>
                  <input className="input" name={`c_${c.id}`} placeholder="0-10" />
                </label>
              ))}
              <label className="block md:col-span-2">
                <div className="text-sm text-text-secondary">Public comment</div>
                <input className="input" name="publicComment" placeholder="Коротко и по делу" />
              </label>
              <label className="block md:col-span-2">
                <div className="text-sm text-text-secondary">Private note</div>
                <input className="input" name="privateNote" placeholder="Только судьи/админ" />
              </label>
              <button className="btn-primary md:col-span-2" type="submit">Save score</button>
            </form>
          </div>
        ))}
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/profile/page.tsx <<'EOF'
import { getSession } from "@/lib/auth";
export default async function Profile() {
  const u = await getSession();
  return (
    <div>
      <h1 className="text-4xl font-bold">Profile</h1>
      <div className="mt-6 card">
        <div className="text-text-secondary">Username</div>
        <div className="text-xl font-semibold">@{u?.username}</div>
        <div className="mt-4 text-text-secondary">Role: {u?.role}</div>
      </div>
    </div>
  );
}
EOF

cat > src/app/\\(platform\\)/settings/page.tsx <<'EOF'
export default async function Settings() {
  return (
    <div>
      <h1 className="text-4xl font-bold">Settings</h1>
      <div className="mt-6 card text-text-secondary">Настройки (MVP). Здесь можно добавить уведомления, приватность, смену пароля.</div>
    </div>
  );
}
EOF

cat > src/app/admin/layout.tsx <<'EOF'
import { getSession } from "@/lib/auth";
import { redirect } from "next/navigation";

export default async function AdminLayout({ children }: { children: React.ReactNode }) {
  const u = await getSession();
  if (!u) redirect("/login");
  if (u.role !== "ADMIN") redirect("/dashboard");
  return <div className="max-w-6xl mx-auto px-6 py-10">{children}</div>;
}
EOF

cat > src/app/admin/page.tsx <<'EOF'
import Link from "next/link";
export default function AdminHome() {
  return (
    <div>
      <h1 className="text-4xl font-bold">Admin</h1>
      <p className="mt-3 text-text-secondary">Модерация, баны, кики, аудит.</p>
      <div className="mt-8 grid md:grid-cols-3 gap-4">
        <Link className="card hover:border-accent-lime/40" href="/admin/users">Users</Link>
        <Link className="card hover:border-accent-lime/40" href="/admin/rounds">Rounds</Link>
        <Link className="card hover:border-accent-lime/40" href="/admin/audit">Audit log</Link>
      </div>
    </div>
  );
}
EOF

cat > src/app/admin/users/page.tsx <<'EOF'
import { prisma } from "@/lib/db";

export default async function UsersAdmin() {
  const users = await prisma.user.findMany({ orderBy: { createdAt: "desc" }, take: 50 });
  return (
    <div>
      <h1 className="text-4xl font-bold">Users</h1>
      <div className="mt-6 space-y-3">
        {users.map(u => (
          <div key={u.id} className="card flex items-center justify-between gap-4">
            <div>
              <div className="font-semibold">@{u.username} <span className="text-text-secondary">({u.role})</span></div>
              <div className="text-sm text-text-secondary">{u.email}</div>
              {u.bannedUntil && <div className="text-sm text-red-300">BANNED until {u.bannedUntil.toISOString()} — {u.banReason}</div>}
            </div>
            <form action={`/api/admin/users/${u.id}/ban`} method="post" className="flex gap-2 items-center">
              <input className="input w-[220px]" name="reason" placeholder="ban reason" />
              <input className="input w-[160px]" name="hours" placeholder="hours (e.g. 24)" />
              <button className="btn-secondary" type="submit">Ban</button>
            </form>
          </div>
        ))}
      </div>
    </div>
  );
}
EOF

cat > src/app/admin/rounds/page.tsx <<'EOF'
import { prisma } from "@/lib/db";

export default async function RoundsAdmin() {
  const rounds = await prisma.round.findMany({ orderBy: { createdAt: "desc" }, include: { _count: { select: { participants: true }}} });
  return (
    <div>
      <h1 className="text-4xl font-bold">Rounds</h1>
      <div className="mt-6 space-y-3">
        {rounds.map(r => (
          <div key={r.id} className="card">
            <div className="flex justify-between">
              <div className="font-semibold">{r.title}</div>
              <div className="text-sm text-text-secondary">{r.status}</div>
            </div>
            <div className="mt-2 text-text-secondary">participants: {r._count.participants}</div>
            <form className="mt-4 flex gap-2 items-center" action={`/api/admin/rounds/${r.id}/kick`} method="post">
              <input className="input w-[260px]" name="userId" placeholder="userId to kick" />
              <input className="input w-[260px]" name="reason" placeholder="reason" />
              <button className="btn-secondary" type="submit">Kick from round</button>
            </form>
          </div>
        ))}
      </div>
    </div>
  );
}
EOF

cat > src/app/admin/audit/page.tsx <<'EOF'
import { prisma } from "@/lib/db";

export default async function Audit() {
  const logs = await prisma.auditLog.findMany({ orderBy: { createdAt: "desc" }, take: 100, include: { actor: true } });
  return (
    <div>
      <h1 className="text-4xl font-bold">Audit log</h1>
      <div className="mt-6 space-y-3">
        {logs.map(l => (
          <div key={l.id} className="card">
            <div className="text-sm text-text-secondary">{l.createdAt.toISOString()}</div>
            <div className="mt-1"><span className="font-semibold">@{l.actor.username}</span> — {l.action}</div>
            <div className="mt-1 text-text-secondary">{l.targetType}:{l.targetId}</div>
          </div>
        ))}
      </div>
    </div>
  );
}
EOF

# ---------------- API ----------------
cat > src/app/api/me/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { getSession } from "@/lib/auth";

export async function GET() {
  const u = await getSession();
  if (!u) return NextResponse.json({ success: false, error: "Not authenticated" }, { status: 401 });
  return NextResponse.json({ success: true,  u });
}
EOF

cat > src/app/api/auth/register/route.ts <<'EOF'
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { createSession, hashPassword, setSessionCookie } from "@/lib/auth";
import { z } from "zod";
import { rateLimit } from "@/lib/rateLimit";

const schema = z.object({
  username: z.string().min(3).max(20).regex(/^[a-zA-Z0-9_]+$/),
  email: z.string().email(),
  password: z.string().min(8)
});

export async function POST(req: NextRequest) {
  const ip = req.headers.get("x-forwarded-for") || "local";
  const rl = rateLimit(`register:${ip}`, 10, 15 * 60 * 1000);
  if (!rl.ok) return NextResponse.json({ success: false, error: "Rate limited" }, { status: 429 });

  try {
    const body = schema.parse(await req.json());

    const exists = await prisma.user.findFirst({ where: { OR: [{ email: body.email }, { username: body.username }] } });
    if (exists) return NextResponse.json({ success: false, error: "Username or email already exists" }, { status: 400 });

    const user = await prisma.user.create({
       { username: body.username, email: body.email, passwordHash: await hashPassword(body.password), role: "USER" }
    });

    const token = await createSession(user.id);
    setSessionCookie(token);

    await prisma.user.update({ where: { id: user.id },  { lastLoginAt: new Date() } });

    return NextResponse.json({ success: true,  { id: user.id, username: user.username, role: user.role } });
  } catch {
    return NextResponse.json({ success: false, error: "Invalid input" }, { status: 400 });
  }
}
EOF

cat > src/app/api/auth/login/route.ts <<'EOF'
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { createSession, setSessionCookie, verifyPassword, hashPassword } from "@/lib/auth";
import { z } from "zod";
import { rateLimit } from "@/lib/rateLimit";

const schema = z.object({ username: z.string().min(1), password: z.string().min(1) });

export async function POST(req: NextRequest) {
  const ip = req.headers.get("x-forwarded-for") || "local";
  const rl = rateLimit(`login:${ip}`, 20, 15 * 60 * 1000);
  if (!rl.ok) return NextResponse.json({ success: false, error: "Rate limited" }, { status: 429 });

  try {
    const { username, password } = schema.parse(await req.json());

    const disableDefaultAdmin = process.env.DISABLE_DEFAULT_ADMIN === "true";
    if (!disableDefaultAdmin && username === "admin" && password === "admin") {
      let admin = await prisma.user.findUnique({ where: { username: "admin" } });
      if (!admin) {
        admin = await prisma.user.create({
           { username: "admin", email: "admin@digitalhustlas.dev", passwordHash: await hashPassword("admin"), role: "ADMIN" }
        });
      } else if (admin.role !== "ADMIN") {
        admin = await prisma.user.update({ where: { id: admin.id },  { role: "ADMIN" } });
      }
      const token = await createSession(admin.id);
      setSessionCookie(token);
      await prisma.user.update({ where: { id: admin.id },  { lastLoginAt: new Date() } });
      return NextResponse.json({ success: true,  { id: admin.id, username: admin.username, role: admin.role } });
    }

    const user = await prisma.user.findUnique({ where: { username } });
    if (!user) return NextResponse.json({ success: false, error: "Invalid credentials" }, { status: 401 });

    if (user.bannedUntil && user.bannedUntil > new Date()) {
      return NextResponse.json({ success: false, error: "Account banned" }, { status: 403 });
    }

    const ok = await verifyPassword(password, user.passwordHash);
    if (!ok) return NextResponse.json({ success: false, error: "Invalid credentials" }, { status: 401 });

    const token = await createSession(user.id);
    setSessionCookie(token);
    await prisma.user.update({ where: { id: user.id },  { lastLoginAt: new Date() } });

    return NextResponse.json({ success: true,  { id: user.id, username: user.username, role: user.role } });
  } catch {
    return NextResponse.json({ success: false, error: "Invalid input" }, { status: 400 });
  }
}
EOF

cat > src/app/api/auth/logout/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { cookies } from "next/headers";
import { deleteSessionByToken } from "@/lib/auth";

export async function POST() {
  const token = cookies().get("dh_session")?.value;
  if (token) await deleteSessionByToken(token);
  cookies().delete("dh_session");
  return NextResponse.json({ success: true });
}
EOF

cat > src/app/api/rounds/route.ts <<'EOF'
import { NextRequest, NextResponse } from "next/server";
import { prisma } from "@/lib/db";

export async function GET(req: NextRequest) {
  const { searchParams } = new URL(req.url);
  const status = searchParams.get("status") || undefined;
  const visibility = searchParams.get("visibility") || "PUBLIC";

  const rounds = await prisma.round.findMany({
    where: { visibility: visibility as any, ...(status ? { status: status as any } : {}) },
    orderBy: { startAt: "desc" }
  });

  return NextResponse.json({ success: true,  rounds });
}
EOF

cat > src/app/api/rounds/\\[id\\]/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { prisma } from "@/lib/db";

export async function GET(_: Request, { params }: { params: { id: string } }) {
  const r = await prisma.round.findUnique({ where: { id: params.id }, include: { rules: true, criteria: true } });
  if (!r) return NextResponse.json({ success: false, error: "Not found" }, { status: 404 });
  return NextResponse.json({ success: true,  r });
}
EOF

cat > src/app/api/rounds/\\[id\\]/join/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";
import { audit } from "@/lib/audit";

export async function POST(_: Request, { params }: { params: { id: string } }) {
  const u = await getSession();
  if (!u) return NextResponse.redirect(new URL("/login", process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));

  const round = await prisma.round.findUnique({ where: { id: params.id }, include: { _count: { select: { participants: true }}} });
  if (!round) return NextResponse.json({ success: false, error: "Not found" }, { status: 404 });

  if (round.maxParticipants && round._count.participants >= round.maxParticipants) {
    return NextResponse.json({ success: false, error: "Round is full" }, { status: 400 });
  }

  await prisma.participant.upsert({
    where: { roundId_userId: { roundId: round.id, userId: u.id } },
    update: { kickedAt: null, kickReason: null },
    create: { roundId: round.id, userId: u.id }
  });

  await audit(u.id, "JOIN_ROUND", "round", round.id, { userId: u.id });

  return NextResponse.redirect(new URL(`/rounds/${round.id}`, process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));
}
EOF

cat > src/app/api/rounds/\\[id\\]/submissions/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";
import { audit } from "@/lib/audit";
import { rateLimit } from "@/lib/rateLimit";
import { mkdir, writeFile } from "fs/promises";
import path from "path";

function maxBytes() {
  return (parseInt(process.env.MAX_FILE_SIZE_MB || "50", 10)) * 1024 * 1024;
}

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const u = await getSession();
  if (!u) return NextResponse.json({ success: false, error: "Not authenticated" }, { status: 401 });

  const rl = rateLimit(`upload:${u.id}`, 30, 15 * 60 * 1000);
  if (!rl.ok) return NextResponse.json({ success: false, error: "Rate limited" }, { status: 429 });

  const round = await prisma.round.findUnique({ where: { id: params.id }, include: { rules: true } });
  if (!round) return NextResponse.json({ success: false, error: "Not found" }, { status: 404 });

  const participant = await prisma.participant.findUnique({ where: { roundId_userId: { roundId: round.id, userId: u.id } } }).catch(()=>null);
  if (!participant || participant.kickedAt) return NextResponse.json({ success: false, error: "Not a participant" }, { status: 403 });

  const form = await req.formData();
  const file = form.get("file");
  if (!(file instanceof File)) return NextResponse.json({ success: false, error: "File required" }, { status: 400 });

  if (file.size > maxBytes()) return NextResponse.json({ success: false, error: "File too large" }, { status: 400 });

  const mime = file.type || "";
  const okMime = ["audio/mpeg","audio/wav","audio/aiff","audio/x-aiff","audio/mp3"].some(m => mime.includes(m.split("/")[1]) || mime === m);
  if (!okMime) return NextResponse.json({ success: false, error: "Invalid mime" }, { status: 400 });

  const uploadsDir = path.join(process.cwd(), "uploads");
  await mkdir(uploadsDir, { recursive: true });

  const safeName = (file.name || "audio").replace(/[^a-zA-Z0-9._-]/g, "_");
  const filename = `${Date.now()}_${u.id}_${safeName}`;
  const filePath = path.join(uploadsDir, filename);

  const buf = Buffer.from(await file.arrayBuffer());
  await writeFile(filePath, buf);

  const bpm = form.get("bpm")?.toString() || null;
  const key = form.get("key")?.toString() || null;
  const daw = form.get("daw")?.toString() || null;

  const created = await prisma.submission.upsert({
    where: { roundId_userId: { roundId: round.id, userId: u.id } },
    update: {
      filePath,
      originalName: file.name || "audio",
      mimeType: mime || "application/octet-stream",
      sizeBytes: file.size,
      bpm: bpm ? parseInt(bpm, 10) : null,
      key,
      daw
    },
    create: {
      roundId: round.id,
      userId: u.id,
      filePath,
      originalName: file.name || "audio",
      mimeType: mime || "application/octet-stream",
      sizeBytes: file.size,
      bpm: bpm ? parseInt(bpm, 10) : null,
      key,
      daw
    }
  });

  await audit(u.id, "UPLOAD_SUBMISSION", "submission", created.id, { roundId: round.id, sizeBytes: file.size });

  return NextResponse.redirect(new URL(`/rounds/${round.id}`, process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));
}
EOF

cat > src/app/api/files/\\[submissionId\\]/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";
import fs from "fs";

export async function GET(_: Request, { params }: { params: { submissionId: string } }) {
  const u = await getSession();
  if (!u) return NextResponse.json({ success: false, error: "Not authenticated" }, { status: 401 });

  const s = await prisma.submission.findUnique({ where: { id: params.submissionId } });
  if (!s) return NextResponse.json({ success: false, error: "Not found" }, { status: 404 });

  const isParticipant = await prisma.participant.findUnique({ where: { roundId_userId: { roundId: s.roundId, userId: u.id } } }).catch(()=>null);
  const isJudge = await prisma.judgeAssignment.findUnique({ where: { roundId_userId: { roundId: s.roundId, userId: u.id } } }).catch(()=>null);

  if (u.role !== "ADMIN" && !isJudge && !isParticipant && s.userId !== u.id) {
    return NextResponse.json({ success: false, error: "Forbidden" }, { status: 403 });
  }

  if (!fs.existsSync(s.filePath)) return NextResponse.json({ success: false, error: "File missing" }, { status: 404 });

  const stream = fs.createReadStream(s.filePath);
  return new NextResponse(stream as any, {
    headers: {
      "Content-Type": s.mimeType || "application/octet-stream",
      "Content-Disposition": `inline; filename="${encodeURIComponent(s.originalName || "audio")}"`,
      "Cache-Control": "private, max-age=0"
    }
  });
}
EOF

cat > src/app/api/judge/\\[roundId\\]/submissions/\\[submissionId\\]/score/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { prisma } from "@/lib/db";
import { getSession } from "@/lib/auth";
import { calculateTotalScore } from "@/lib/scoring";
import { audit } from "@/lib/audit";

export async function POST(req: Request, { params }: { params: { roundId: string; submissionId: string } }) {
  const u = await getSession();
  if (!u) return NextResponse.json({ success: false, error: "Not authenticated" }, { status: 401 });

  const assigned = await prisma.judgeAssignment.findUnique({ where: { roundId_userId: { roundId: params.roundId, userId: u.id } } }).catch(()=>null);
  if (u.role !== "ADMIN" && !assigned) return NextResponse.json({ success: false, error: "Forbidden" }, { status: 403 });

  const submission = await prisma.submission.findUnique({ where: { id: params.submissionId } });
  if (!submission || submission.roundId !== params.roundId) return NextResponse.json({ success: false, error: "Not found" }, { status: 404 });

  const form = await req.formData();
  const criteria = await prisma.judgingCriteria.findMany({ where: { roundId: params.roundId }, orderBy: { order: "asc" } });

  const scores: Record<string, number> = {};
  for (const c of criteria) {
    const v = form.get(`c_${c.id}`)?.toString();
    const n = v ? Math.max(0, Math.min(c.maxScore, parseFloat(v))) : 0;
    scores[c.id] = Number.isFinite(n) ? n : 0;
  }

  const total = calculateTotalScore(scores, criteria);
  const publicComment = form.get("publicComment")?.toString() || null;
  const privateNote = form.get("privateNote")?.toString() || null;

  const saved = await prisma.score.upsert({
    where: { submissionId_judgeId: { submissionId: submission.id, judgeId: u.id } },
    update: { criteriaJson: JSON.stringify(scores), totalScore: total, publicComment, privateNote },
    create: { submissionId: submission.id, judgeId: u.id, criteriaJson: JSON.stringify(scores), totalScore: total, publicComment, privateNote }
  });

  await audit(u.id, "JUDGE_SCORE", "score", saved.id, { submissionId: submission.id, totalScore: total });

  return NextResponse.redirect(new URL(`/judge/${params.roundId}`, process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));
}
EOF

cat > src/app/api/admin/users/\\[id\\]/ban/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { getSession, invalidateUserSessions } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { audit } from "@/lib/audit";

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const u = await getSession();
  if (!u || u.role !== "ADMIN") return NextResponse.json({ success: false, error: "Forbidden" }, { status: 403 });

  const form = await req.formData();
  const reason = (form.get("reason")?.toString() || "policy violation").slice(0, 300);
  const hours = parseInt(form.get("hours")?.toString() || "24", 10);
  const bannedUntil = new Date(Date.now() + Math.max(1, hours) * 3600 * 1000);

  const target = await prisma.user.update({
    where: { id: params.id },
     { bannedUntil, banReason: reason }
  });

  await invalidateUserSessions(target.id);
  await audit(u.id, "BAN_USER", "user", target.id, { bannedUntil, reason });

  return NextResponse.redirect(new URL("/admin/users", process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));
}
EOF

cat > src/app/api/admin/rounds/\\[id\\]/kick/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { getSession } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { audit } from "@/lib/audit";

export async function POST(req: Request, { params }: { params: { id: string } }) {
  const u = await getSession();
  if (!u || u.role !== "ADMIN") return NextResponse.json({ success: false, error: "Forbidden" }, { status: 403 });

  const form = await req.formData();
  const userId = form.get("userId")?.toString();
  const reason = (form.get("reason")?.toString() || "rule violation").slice(0, 300);

  if (!userId) return NextResponse.json({ success: false, error: "userId required" }, { status: 400 });

  const p = await prisma.participant.update({
    where: { roundId_userId: { roundId: params.id, userId } },
     { kickedAt: new Date(), kickReason: reason }
  }).catch(() => null);

  if (!p) return NextResponse.json({ success: false, error: "Participant not found" }, { status: 404 });

  await audit(u.id, "KICK_FROM_ROUND", "participant", p.id, { roundId: params.id, userId, reason });
  return NextResponse.redirect(new URL("/admin/rounds", process.env.NEXT_PUBLIC_APP_URL || "http://localhost:3000"));
}
EOF

cat > src/app/api/admin/audit/route.ts <<'EOF'
import { NextResponse } from "next/server";
import { getSession } from "@/lib/auth";
import { prisma } from "@/lib/db";

export async function GET() {
  const u = await getSession();
  if (!u || u.role !== "ADMIN") return NextResponse.json({ success: false, error: "Forbidden" }, { status: 403 });

  const logs = await prisma.auditLog.findMany({ orderBy: { createdAt: "desc" }, take: 200 });
  return NextResponse.json({ success: true,  logs });
}
EOF

cat > src/tests/scoring.test.ts <<'EOF'
import { describe, it, expect } from "vitest";
import { calculateTotalScore } from "@/lib/scoring";

describe("scoring", () => {
  it("calculates weighted sum", () => {
    const criteria: any = [
      { id: "a", weight: 1.0 },
      { id: "b", weight: 2.0 }
    ];
    const total = calculateTotalScore({ a: 5, b: 4 }, criteria);
    expect(total).toBe(13);
  });
});
EOF

cat > src/tests/rbac.test.ts <<'EOF'
import { describe, it, expect } from "vitest";
import { hasRole, PERMS } from "@/lib/rbac";
import { Role } from "@prisma/client";

describe("rbac", () => {
  it("allows admin", () => {
    expect(hasRole(Role.ADMIN, PERMS.ADMIN)).toBe(true);
    expect(hasRole(Role.USER, PERMS.ADMIN)).toBe(false);
  });
});
EOF

cat > README.md <<'EOF'
# Digital Hustlas (Replit-ready)

## Run
```bash
npm i
cp .env.example .env
# set DATABASE_URL + AUTH_SECRET in Replit Secrets
npm run prisma:migrate
npm run prisma:seed
npm run dev
