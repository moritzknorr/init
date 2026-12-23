---
description: Dokumentiert relevante Änderungen (README.md, AGENTS.md, CONTEXT.md), committet, pusht und deployed (Standard: DEV/TEST; PROD nur mit expliziter Freigabe).
---

Führe den kompletten Abschluss-Workflow (**Dokumentieren → Committen → Pushen → Deployen**) für den aktuellen Arbeitsstand im Repository durch.

Zusätzliche Anweisungen / Argumente aus dem Aufruf:
$ARGUMENTS

### 1. Änderungen & Repo-Dokumentation prüfen (`README.md`, `AGENTS.md`, `CONTEXT.md`)
- Prüfe `git status` und `git diff` (staged + unstaged), um alle Änderungen der aktuellen Session vollständig zu erfassen.
- **Single-Source-of-Truth (Code-zentriert im Repo):** Im Projekt-Repository wird ausschließlich dokumentiert, **wie dieser Code gebaut, konfiguriert, getestet, deployed und intern strukturiert ist** (keine allgemeinen Kunden-Dossiers, Verträge oder fremden Nachbarsysteme):
  - **`README.md`**: Setup, Installation, CLI-Aufrufe, lokale Architektur des Repos, Env-Variablen (z. B. `secrets.example.env`).
  - **`AGENTS.md`**: Repo-spezifische Regeln, Build-/Test-/Deploy-Befehle für *dieses* Repo, Code-Konventionen und lokale Fallstricke.
  - **`CONTEXT.md`**: Aktueller Arbeitsstand im Repo, gelöste technische Probleme, letzte Code-Entscheidungen und offene Code-ToDos.
- **WICHTIG bei fehlenden Dateien:** Aktualisiere nur die Dateien, die im Repository bereits existieren. Falls **`README.md`** oder **`AGENTS.md`** (oder `CONTEXT.md`) **nicht vorhanden** sind, lege sie **nicht** ungefragt an, sondern **gib dem User kurz Bescheid**, welche dieser Dateien fehlt!

### 2. Safety- & Pre-Flight-Check
- **Secret- & Payload-Guard:** Stelle vor `git add` sicher, dass **keine** Secrets (`.env`, `secrets.env`, `client_secret*.json`, Keys, Tokens), Kunden-Rohdaten (`deliverables/`, `.csv`, `.xlsx`, `.pdf` mit Kundendaten) oder temporäre Debug-Dateien gestaged werden.
- **Kurz-Verifikation:** Falls Code geändert wurde und im Projekt ein schneller Check (Typecheck, Linter oder Unit-Test) existiert, führe ihn vor dem Commit aus. Bei Fehlern: sofort stoppen und melden.

### 3. Git Commit & Push
- Stage die relevanten Code- und Dokumentations-Änderungen (`git add` gezielt auf die betroffenen Dateien anwenden, kein blindes `git add -A` über ungeprüfte Untracked Files).
- Erstelle einen prägnanten Commit, der Code- und Doku-Update sauber zusammenfasst.
- Pushe den aktuellen Branch zum Remote (`git push`).

### 4. Deployment (mit striktem PROD-Gate)
- Überspringe diesen Schritt, falls in `$ARGUMENTS` explizit `no-deploy` oder `commit-only` angegeben wurde oder das Repository reiner Code/Doku ohne Deployment-Target ist.
- Ermittle das vorgesehene Deployment-Verfahren aus `AGENTS.md`, `README.md`, `scripts/` oder `package.json`.
- **Standard (`DEV` / `TEST`):** Deploye standardmäßig ausschließlich auf `DEV` / `TEST` und verifiziere den Erfolg (z. B. Healthcheck / Log-Check).
- **Striktes PROD-Gate (KRITISCH):**
  - Deploye **NIEMALS** automatisch auf `PROD` / `production` (oder ein Target mit `prod` im Namen/Pfad/Domain).
  - Ein PROD-Deployment ist nur erlaubt, wenn der User im aktuellen Aufruf explizit und unmissverständlich PROD freigegeben hat (z. B. `/push prod`).
  - Besitzt ein Projekt ausschließlich ein PROD-Target (kein DEV/TEST), stoppe nach `git push` und frage vor dem PROD-Deploy kurz nach Freigabe.

### 5. Cross-Project Knowledge Sync (`/home/knorr/assistant/` — Pointer statt Copy-Paste)
- **Strikte Abgrenzung (keine Duplikate zwischen Repo und `assistant`):**
  - **Was ins Projekt-Repo gehört, wird in `/home/knorr/assistant/` NIEMALS kopiert:** Keine CLI-Flags, Env-Var-Listen, Build-/Deploy-Befehle oder interne Modul-/Ordnerstrukturen in `assistant` duplizieren. Stattdessen in `assistant` nur auf das Repo verweisen (z. B. *„Setup, Env-Vars & Deploy siehe `/home/knorr/repos/.../README.md`“*).
  - **Wann `/home/knorr/assistant/` unberührt bleibt:** Ändert sich nur interne Code-Logik, Bugfixes oder Refactorings innerhalb eines bestehenden Repos ohne Auswirkung auf die Außenkante, wird `/home/knorr/assistant/` **nicht** angefasst.
  - **Wann `/home/knorr/assistant/` aktualisiert wird:** Nur wenn sich die **Außenkante / Systemlandschaft** ändert:
    - **`SOURCES.md`**: Neues Repo, geänderter lokaler Pfad/GitHub-URL, neuer AWS-Account/Region oder SFTP-/Drive-Pfad.
    - **`systems/<sys>.md`**: Neue/geänderte AWS-Ressourcen (Lambda-Namen, RDS, S3, EventBridge/Cron), neue Schnittstellen zu Nachbarsystemen/Drittanbietern oder geänderter System-Datenfluss.
    - **`MEMORY.md`**: Neue geschäftliche/fachliche Kunden-Fakten, Mandanten-Besonderheiten, SLAs/Verträge oder übergeordnete Architekturentscheidungen.
    - **`tasks/` (+ `tasks/README.md`)**: Abgeschlossene Kunden-Untersuchung, Incident-Root-Cause-Analyse oder Daten-Export mit dauerhaftem Referenzwert.
- Falls solche Außenkanten-Fakten entstanden sind, ergänze sie gemäß `/home/knorr/assistant/AGENTS.md` (`[verified] ... Source: ... Verified: YYYY-MM-DD`, ersetzte Fakten als `[superseded]`) und committe + pushe den Doku-Sync in `/home/knorr/assistant/`.

### 6. Kompakte Rückmeldung
Gib am Ende eine ultrakompakte Zusammenfassung im Caveman-Format:
- **Repo-Doku:** Welche Dateien (`README.md`, `AGENTS.md`, `CONTEXT.md`) aktualisiert wurden + expliziter Hinweis, falls `README.md` oder `AGENTS.md` im Repo fehlen.
- **Git:** Commit-Hash, Branch & Push-Status.
- **Deploy:** Ziel-Umgebung & Status (oder warum übersprungen / auf PROD-Freigabe wartend).
- **Assistant-Sync (`/home/knorr/assistant/`):** Welche Memory-/System-Dateien aktualisiert & gepusht wurden (oder `keine relevanten Strukturänderungen`).
