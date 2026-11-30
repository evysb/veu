# Véu — 100% offline PDF anonymizer

Véu finds personal data in PDFs, lets you review every mark, and produces an
anonymized copy with **true removal** of the redacted content. All processing
happens on your computer: the PDF and its text are never sent to the internet.
There are no network calls, no telemetry and no cloud AI.

Véu is built for Brazilian documents (LGPD compliance): its detectors target
Brazilian identifiers and Portuguese text, and the user interface is in
Portuguese. A Portuguese version of this document is available in
[LEIA-ME.md](LEIA-ME.md).

Features:

- 23 data types detected, with person names recognized by a language model that
  runs locally;
- **local OCR** for scanned PDFs;
- IT-configurable policy;
- automatic verification of the output;
- audit receipts;
- command line for batch processing.

---

## Installation

### For end users (Windows)

1. Unzip `Veu-<version>-windows.zip` into a folder, for example
   `C:\Programs\Veu`.
2. Open `Veu.exe`.

No Python, internet connection or administrator rights required. OCR and the
name-recognition model are already bundled in the folder. For a Start menu
entry, create a shortcut to `Veu.exe`.

### For end users (macOS)

Requires macOS 13 (Ventura) or newer. There are separate builds for Apple
Silicon (`arm64`, M1 and later) and Intel (`x86_64`) Macs.

1. Unzip `Veu-<version>-macos-<architecture>.zip` and drag `Veu.app` to the
   *Applications* folder.
2. **First launch:** the app is not signed with an Apple Developer ID, so macOS
   refuses to open it. Double-click `Veu.app`, close the warning, then go to
   *System Settings → Privacy & Security* and click *Open Anyway* (on macOS 13
   and 14, right-click → *Open* also works). This is only needed once. IT can
   skip this step with `xattr -dr com.apple.quarantine /Applications/Veu.app`.

No Python, internet connection or administrator rights required. You can also
open a PDF with *Open With → Véu* or by dropping it on the Dock icon. The
command line is at `/Applications/Veu.app/Contents/MacOS/anonimizar`.

### For end users (Linux)

Requires a 64-bit (`x86_64`) Linux from 2022 or later: Ubuntu 22.04, Debian 12,
Fedora 36, Linux Mint 21 or newer (glibc 2.35 or newer).

1. Unpack the archive where it will live, for example:
   ```bash
   mkdir -p ~/Applications && tar -xzf Veu-<version>-linux-x86_64.tar.gz -C ~/Applications
   ```
2. Optional: add a launcher to the applications menu with
   `~/Applications/Veu/instalar.sh` (`--remover` to undo). It also adds Véu to
   *Open With* for PDFs.
3. Launch it from the menu or with `~/Applications/Veu/Veu`.

No Python, internet connection or `sudo` required. The command line is at
`~/Applications/Veu/anonimizar`. If Véu does not open and the terminal shows
`Could not load the Qt platform plugin "xcb"`, install the missing library
(on Ubuntu/Debian, `sudo apt install libxcb-cursor0`).

### For development

Requirements: Python 3.11 or newer (64-bit).

```powershell
cd veu
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m pip install -e .
.\.venv\Scripts\python.exe empacotamento\baixar_modelos.py
```

This setup is the **only step that uses the internet**. It downloads:

- the spaCy Portuguese model (`pt_core_news_md`, about 40 MB), used to
  recognize names;
- the OCR language file (`por.traineddata`, 8 MB), whose SHA-256 is verified.

On macOS and Linux:

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m pip install -e .
.venv/bin/python empacotamento/baixar_modelos.py
```

After that, everything works offline.

## Usage

```powershell
Veu.exe                                       # packaged version
.\.venv\Scripts\python.exe -m veu laudo.pdf  # development version, opening a file directly
```

1. **Open:** click *Abrir PDF…* (Open PDF) or drag the file onto the window.
2. **Detect:** Véu analyzes the document and draws colored boxes over the data
   it finds (one color per type). **Dashed** boxes are pending, **solid** boxes
   are accepted and **dotted gray** boxes were rejected.
3. **Review (required):**
   - click a box (or a row in the list on the right) and press **A** to accept
     or **R** to reject; right-click opens more options, such as
     *Marcar todas as ocorrências* (mark all occurrences) of the same text;
   - **Desenhar caixa (D)** (draw box): drag over the page to redact something
     the program did not detect; **Del** deletes a manual mark;
   - **Buscar termo → Marcar todas** (search term → mark all): marks every
     occurrence of a name, project, etc. (case- and accent-insensitive);
   - the side list filters by type and status and allows bulk accept/reject
     ("pendentes da lista" — "pending in list" — changes only the pending
     detections the filter shows, keeping the ones already accepted or rejected);
   - navigate with **PgUp/PgDown**; zoom with **Ctrl + mouse wheel**,
     **Ctrl+/Ctrl−** and **Ctrl+0** (fit to width).
4. **Anonymize:** *Anonimizar e salvar…* (Anonymize and save, Ctrl+S). Choose
   the redaction style (plain black; labeled, such as `[CPF]`, `[NOME]`,
   `[SAÚDE]`; or labeled with numbered people, see below) and confirm that you
   reviewed the document.
5. **Save:** the default is `file_anonimizado.pdf` in the same folder. **The
   original is never overwritten.**

When done, Véu **reopens the generated PDF**, confirms that nothing redacted
can be extracted, and runs the detectors again to flag any data left
unredacted.

### Numbered people (`[P1]`, `[P2]`…)

With the *Tipo do dado, com cada pessoa numerada* style, every occurrence of
the same person gets the same label, so the text stays readable
(“[P1] reports that [P2]…”) without revealing who is who. Other data keeps its
type label (`[CPF]`, `[SAÚDE]`…).

- Name variants are grouped automatically, ignoring accents, case, titles
  (“Sr.”, “Dra.”) and connectors (“da”, “dos”): “Maria Aparecida Souza”,
  “Sra. Souza” and “MARIA APARECIDA DE SOUZA” all become `[P1]`. A partial name
  that could belong to more than one person (“Maria” with “Maria Souza” and
  “Maria Lima”) gets its own label.
- Numbers follow the order of first appearance and count only names that will
  be redacted. The *Pessoa* column in the side list shows each label.
- Right-click one or more names (on the page or in the list) to:
  **Renomear pessoa…** (rename, e.g. `[PACIENTE]`, applied to every occurrence;
  labels containing part of the person's name are refused),
  **Juntar como a mesma pessoa** (merge) or **Separar como outra pessoa**
  (split).
- The link between labels and names exists only in memory during review. It is
  never written to the PDF, the audit receipt or anywhere else.

Names marked with *Buscar termo → Marcar todas* or listed under
*Sempre tarjar* are of type “Termo marcado” and keep the `[TARJA]` label.

### What anonymization does

- Actually removes the text under the redaction; copy-paste, search or
  extraction cannot recover the value. Text outside the redaction does not move.
- Erases image pixels under the redaction and removes vector drawings covered
  by it. A more aggressive option removes any drawing that touches the
  redaction, but it may erase table lines.
- Removes metadata (author, title, XMP), comments and annotations, form fields,
  embedded attachments, bookmarks, links, JavaScript and invisible text. Hidden
  layers (OCG) are made visible during analysis, so their content also goes
  through detection.
- Saves the file without orphan objects and without a password.

## What is detected

| Type | How it is detected |
|---|---|
| **CPF** (individual taxpayer ID) | with and without mask (including when split across lines), check digits validated; right after the “CPF” label, a masked number with wrong check digits is also marked (lower confidence) |
| **CNPJ** (company taxpayer ID) | numeric and **alphanumeric** (new Receita Federal format), check digits validated |
| **RG** (state ID card) | various formats, only near “RG”, “Identidade”, “SSP”… or the issuing agency |
| **CNH** (driver's license) | 11 digits validated, near “CNH”/“habilitação” |
| **Título de eleitor** (voter ID) | check digits and state code validated |
| **PIS/PASEP/NIS** (social security number) | check digit validated |
| **Cartão SUS (CNS)** (public health card) | 15 digits, official validation (permanent and provisional); right after “Cartão SUS”/“CNS”, also numbers that fail validation |
| **Passport** | near “passaporte” |
| **Health plan and card** | plan name after “Convênio:”/“Plano de saúde:” and card number after “carteirinha”, “carteira do convênio”… (“particular”, “SUS” and blanks are left visible) |
| **Medical record number** | number right after “Prontuário”, “Nº do prontuário”, “Registro hospitalar”… (any format) |
| **Person name** | local language model (spaCy) + first-name and surname lists + context (“Sr.”, “paciente”, “nome:”, “assinado por”…) |
| **Address/CEP** (postal code) | street, number, unit, neighborhood, city/state and CEP; also text after “Endereço:” and “residente na” |
| **City** | by context (“Cidade:”, “Naturalidade:”, “natural de”, “centro de”, “X/SP”, end of the address line); once recognized, every other capitalized occurrence of the same name in the document is also marked |
| **Institution/place** | hospital, clinic, maternity ward, school, company, bakery… followed by a proper name (“Hospital Santa Aurora”, “Colégio Monte Azul”); generic names such as “Clínica Médica” or “Escola Estadual” stay visible |
| **Phone** | landline and mobile, with or without area code (validated) and +55; an invalid area code only in the full format “(00) 90000-1234” |
| **E-mail** | e-mail address format |
| **Date of birth** | dates near “nascimento”, “DN”, “nascido em”… |
| **Occupation** | value after “Profissão:”, “Ocupação:”, “Cargo:” in forms (occupations mentioned in free text are not detected) |
| **License plate** | old format and Mercosul |
| **Health data** (off by default) | ICD-10 codes (after “CID” or with clinical context), sensitive diseases and conditions, medications |
| **Professional registration** | CRM, CRO, COREN, CRP, CRF… |
| **Bank details** | branch and account near keywords |
| **Pix key** | random key (UUID) or value after “chave Pix” |

**Health data is off by default**: it stays in the anonymized PDF. To redact
it, enable the type under *Configurações… → Tipos de dado* or in the policy file
(`SAUDE: ativo: true`). A policy file that lists it as active keeps it active.

**Generic clinical terms** (“laudo”, “exame”, “diagnóstico”, “prontuário” —
report, exam, diagnosis, medical record) **are not redacted on their own**: they
only increase the confidence of nearby health detections.

The dictionaries live in [veu/recursos/](veu/recursos/) (`prenomes.txt`,
`sobrenomes.txt`, `doencas.txt`, `medicamentos.txt`, `termos_clinicos.txt`).
They are plain text files, one term per line, and can be extended.

## Organization policy

The policy defines **what** to look for and **how** to redact it. It is edited
under **Configurações…** (Settings, at the right of the toolbar):

- **Data types:** enable or disable each type and set the *minimum confidence*
  (detections below it are discarded). The default is 0.5.
- **Custom types:** name + regular expression (e.g. “Matrícula funcionário”,
  `MAT-\d{6}`), with their own color and label. The screen shows live what the
  rule matches in a sample text.
- **Always redact:** terms (client names, projects) marked in every occurrence
  and pre-accepted.
- **Exceptions:** terms that are never marked automatically (e.g. your own
  company's name, or a hospital named after a person).
- **Redaction:** default style and handling of vector drawings.
- **Import/Export:** in YAML or JSON.

A complete example is in [docs/politica_exemplo.yaml](docs/politica_exemplo.yaml).
The file is validated on load; errors (invalid regex, unknown type, unknown
field) are shown in Portuguese, pointing to the offending field.

### Where the policy lives (and which one applies)

| Priority | Location | Use |
|---|---|---|
| 1 | environment variable `VEU_POLITICA` | point to a specific file |
| 2 | `%PROGRAMDATA%\Veu\politica.yaml` with `bloqueada: true` | **IT policy**, which users cannot change |
| 3 | `%APPDATA%\Veu\politica.yaml` | user policy (written by the settings screen) |
| 4 | `%PROGRAMDATA%\Veu\politica.yaml` without lock | starting point suggested by IT |
| 5 | built-in default | when no file exists |

**For IT to roll out the same configuration:** export the policy from the
settings screen, add `bloqueada: true` and copy the file to
`C:\ProgramData\Veu\politica.yaml` on each machine (or via GPO/Intune).

On macOS, `%PROGRAMDATA%\Veu` is `/Library/Application Support/Veu` and
`%APPDATA%\Veu` is `~/Library/Application Support/Veu` (deploy via MDM, such as
Jamf or Intune).

On Linux, `%PROGRAMDATA%\Veu\politica.yaml` is `/etc/veu/politica.yaml` and
`%APPDATA%\Veu` is `~/.config/veu` (or `$XDG_CONFIG_HOME/veu`).

## Scanned PDFs (OCR)

Véu decides, page by page, when to apply OCR:

- **page without text** (scanned): OCR of the whole page;
- **unreadable text** (font without a character map): OCR of the whole page;
- **native text with large images** (e.g. a scanned document pasted into a
  report): OCR of the images only.

OCR uses Tesseract 5, already built into the PDF library, with the Portuguese
`tessdata_best` model. On scanned pages, redaction **erases the image pixels**.
During verification, Véu rebuilds the page from the images alone (without the
black boxes on top) and runs OCR again, to prove nothing was left behind.

> ⚠ **OCR can make mistakes**: swapping characters (`O`↔`0`, `@`→`Q`), merging
> or splitting words, missing small, handwritten or rotated text. Véu recognizes
> e-mails whose `@` was read as `Q`, `©`, `®`, `&` or `(a)`, but other misreadings
> can still keep a piece of data from being detected. On OCR pages,
> Véu shows a warning, and **visual review matters even more**. OCR boxes are
> enlarged automatically, because OCR tends to return tight boxes.

OCR resolution and activation are under *Configurações… → OCR e auditoria*
(Settings → OCR and audit).

## Audit

On every anonymization, Véu writes a **receipt** to
`%LOCALAPPDATA%\Veu\auditoria\recibos.jsonl` (on macOS,
`~/Library/Application Support/Veu/auditoria/recibos.jsonl`; on Linux,
`~/.local/share/veu/auditoria/recibos.jsonl`) containing:

- date and time;
- system user and machine name;
- SHA-256 of the original file and of the output;
- number of pages, including how many went through OCR;
- number of redactions per type;
- how many marks were added and how many were rejected manually;
- redaction style and, for numbered people, how many people were labeled
  (never who);
- verification result;
- program and policy version.

**Redacted values are never recorded.** Since file names may contain personal
data (`laudo_maria_silva.pdf`), by default files are identified **by hash
only**. To include the file name and folder, enable the option in the policy.

The history is shown under **Histórico…** (History), and the *Exportar CSV*
(Export CSV) button produces a `;`-separated file with correct accents that
opens directly in Excel. From the command line:
`anonimizar --historico-csv historico.csv`.

## Command line (batches)

```powershell
anonimizar laudo.pdf                                   # analyze only and list findings (nothing is written)
anonimizar laudo.pdf --sem-revisao                     # writes laudo_anonimizado.pdf
anonimizar laudos\ --pasta-saida anonimizados --sem-revisao --politica politica.yaml
anonimizar entrada.pdf --saida saida.pdf --sem-revisao --estilo rotulo
anonimizar entrada.pdf --sem-revisao --estilo pessoas  # names become [P1], [P2]…
anonimizar --historico-csv historico.csv
anonimizar --help
```

- Without `--sem-revisao` (no review), the CLI **writes no files**. It lists
  the detections, showing only the start of each match, because terminal
  history is persisted. `--mostrar-trechos` shows full matches.
- With `--sem-revisao`, **everything detected is redacted without human
  review**, and the CLI prints a warning. Use this mode only for low-risk
  batches and spot-check a sample of the results.
- Other options: `--senha` for password-protected PDFs and `--sem-ocr` to
  disable OCR.
- Exit codes: `0` success · `1` verification found problems ·
  `2` nothing was written (missing `--sem-revisao`) · `3` usage or file error.

In the development version, the command is `.\.venv\Scripts\anonimizar.exe`
(`.venv/bin/anonimizar` on macOS and Linux).

## Packaging

### Windows

```powershell
powershell -ExecutionPolicy Bypass -File empacotamento\construir.ps1
```

The script, in order:

1. downloads and verifies the models;
2. runs the tests;
3. generates the icon;
4. runs PyInstaller ([empacotamento/veu.spec](empacotamento/veu.spec));
5. **tests the generated executables**: `anonimizar.exe` on a native and a
   scanned medical record, and `Veu.exe` with a startup test;
6. produces `dist\Veu-<version>-windows.zip`.

The output takes about 350 MB unpacked and 155 MB zipped. It contains
`Veu.exe`, `anonimizar.exe`, the name model, OCR, the dictionaries, the sample
policy and the Portuguese `LEIA-ME.md`.

### macOS

```bash
bash empacotamento/construir.sh
```

Same steps as on Windows, plus signing. The script:

1. downloads and verifies the models, runs the tests and generates the icon
   (`veu.icns`);
2. runs PyInstaller, which produces `dist/Veu.app` with `Veu` and `anonimizar`
   in `Contents/MacOS/`;
3. signs the app: *ad hoc* by default, or with your certificate if you set
   `VEU_IDENTIDADE="Developer ID Application: …"`;
4. tests `anonimizar` on a native and a scanned medical record, and `Veu` with a
   startup test;
5. produces `dist/Veu-<version>-macos-<architecture>.zip`, with `Veu.app`, the
   sample policy and `LEIA-ME.md`.

The app takes about 260 MB, and the `.zip` 145 MB. Points to note:

- **Architecture:** the build runs only on the same architecture as the Mac
  that built it. The Intel (`x86_64`) version is built by GitHub Actions
  ([.github/workflows/macos-intel.yml](.github/workflows/macos-intel.yml)) on a
  `macos-15-intel` runner: run *Build macOS (Intel)* from the *Actions* tab,
  entering a tag (for example `v0.3.2`) to attach the `.zip` to that release.
  Pushing a `v*` tag also runs it and attaches the `.zip` if the release already
  exists. Without a tag, the `.zip` is available as the run's artifact.
- **Minimum macOS:** 13. PySide6 is pinned below 6.12 because Qt 6.12 does not
  open on macOS versions older than 14.4.
- **Gatekeeper:** without a Developer ID and notarization (`xcrun notarytool`),
  users have to allow the app on first launch (see *Installation*).

### Linux

```bash
bash empacotamento/construir_linux.sh
```

Same steps as on macOS, without signing. The script:

1. downloads and verifies the models, runs the tests and generates the icon
   (`veu.png`);
2. runs PyInstaller, which produces `dist/Veu/` with `Veu` and `anonimizar`;
3. tests `anonimizar` on a native and a scanned medical record, and `Veu` with a
   startup test in a real window (X11; without a display it uses `xvfb-run`);
4. produces `dist/Veu-<version>-linux-<architecture>.tar.gz`, with the folder,
   the sample policy, `LEIA-ME.md`, the icon and `instalar.sh`
   ([empacotamento/linux/instalar.sh](empacotamento/linux/instalar.sh)), which
   adds the menu launcher. It is a `.tar.gz` rather than a `.zip` to keep
   symbolic links and executable permissions.

Points to note:

- **glibc:** the build only runs on distributions whose glibc is the same as or
  newer than the build machine's. That is why the released version is built by
  GitHub Actions ([.github/workflows/linux.yml](.github/workflows/linux.yml)) on
  an `ubuntu-22.04` runner (glibc 2.35), the same way as the Intel macOS
  version: run *Build Linux* from the *Actions* tab with a tag, or push a `v*`
  tag.
- **System libraries:** Qt needs some X11 libraries (`libxcb-cursor0`,
  `libxkbcommon-x11-0` and others); the workflow lists them. PyInstaller copies
  into the package the ones it finds on the build machine.
- **Architecture:** `x86_64` only for now.

## Tests

```powershell
.\.venv\Scripts\python.exe -m pytest
```

On macOS and Linux, `.venv/bin/python -m pytest`. On macOS, and on Linux
without a display, the interface tests run with Qt's `offscreen` platform (no
windows are shown).

The test PDFs are **synthetic, with fictitious data**: native text, multiple
columns, a table, text split across lines, a rotated page, a scanned page, a
medical record with every data type, and a 50-page document. To generate them
into a folder for manual testing:

```powershell
.\.venv\Scripts\python.exe -m tests.fixtures.gerar_pdfs exemplos
```

## Known limitations

- **No detector is 100% accurate.** There will be false positives (e.g. a
  protocol number shaped like a phone number, a common word that is also a
  name) and false negatives (unusual formats, foreign or rare names). That is
  why **human review is required**.
- **Names:** a first name alone (“Rosa”, “Glória”) is only marked with a
  trigger nearby (“Sra. Rosa”, “Paciente: Rosa”). Place and institution names
  derived from person names (“Hospital São Lucas”, “Rua João Pessoa”) are not
  marked as people; they are marked as an institution or address instead.
- **Cities** are recognized only by context (there is no list of
  municipalities). A city mentioned without any context, and never elsewhere
  in the document with context, is not detected. To keep your own hospital or
  city visible, add it to **Exceções**.
- **Health:** the dictionary covers the most common diseases and medications,
  but is not exhaustive. Ambiguous acronyms (AVC, AAS) are only marked with
  clinical context nearby.
- **Exceptions** only remove detections that fall **entirely** within the
  exception term.
- **OCR** (see above): recognition errors let data slip through undetected.
  Review scanned pages carefully.
- Text drawn as **vector outlines** (rather than text) is not detected and is
  only removed if you cover it with a manual box.
- Password-protected PDFs are opened with the password; the output is saved
  without a password.
- **PyMuPDF pinned to 1.28.2:** versions 2.0 and 2.1 shift the text that comes
  after a redaction. An automated test
  ([tests/test_regressao_pymupdf.py](tests/test_regressao_pymupdf.py)) catches
  the problem if the version is upgraded.

## License

Véu is distributed under the **AGPL-3.0** (see [LICENSE](LICENSE)). The full
source code is available in this repository. Anyone who modifies Véu and
distributes it, or offers it to others over a network, must make the source
code of their changes available under the same license.

### Third-party licenses

| Component | License |
|---|---|
| PyMuPDF / MuPDF | AGPL-3.0 |
| PySide6 (Qt) | LGPL-3.0 |
| spaCy | MIT |
| `pt_core_news_md` model | CC BY-SA 4.0 |
| Tesseract (built into MuPDF) and `por.traineddata` (tessdata_best) | Apache-2.0 |
| pydantic, PyYAML, pytest | MIT |
| PyInstaller (build only) | GPL-2.0 with an exception for the generated executable |
