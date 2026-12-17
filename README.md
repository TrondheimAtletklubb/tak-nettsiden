<div align='center'>
 <img src="./src/assets/logo-tak-transparent.webp" alt="Trondheim Atletklubb Logo"/>
</div>

# Trondheim Atletklubb Nettsiden

[Besøk atletklubben.no](https://atletklubben.no/)

## Summary

Denne nettsiden gir informasjon om Trondheim Atletklubb. Fase én viser:

- En navigasjonslinje
- En hoveddel for å formidle hva klubben handler om i én visning
- En tjenestedel
- En Om-del
- En kontaktdel med et Google-kart som er klikkbart for veibeskrivelse.
- Bunntekst

## Tech Stack

- Vite/ReactJS
- Sass
- Github-sider

## Oppsett

Dette prosjektet bruker Yarn som pakkebehandler via Node.js Corepack.

### Forutsetninger
- Node.js 24.15.0 eller høyere (se `.tool-versions`)
- Corepack aktivert

### Installasjon

1. Sørg for at du har riktig Node.js-versjon:
```bash
node --version  # Skal være v24.15.0 eller høyere
```

2. Aktiver Corepack (hvis ikke allerede aktivert):
```bash
corepack enable
```

3. Installer avhengigheter:
```bash
yarn install
```

4. Start utviklingsserveren:
```bash
yarn dev
```

## Testing

Prosjektet har to typer tester:

### Komponent-tester (Vitest)
Tester individuelle React-komponenter:

```bash
# Kjør tester i watch-modus
yarn test:unit

# Kjør tester én gang
yarn test:unit:run

# Kjør tester med UI
yarn test:unit:ui
```

### Visuell regresjonstesting (Playwright)
Tester at UI-et ser riktig ut på tvers av nettlesere:

```bash
# Kjør alle visuelle tester
yarn test

# Kjør tester med synlig nettleser
yarn test:headed

# Kjør tester med UI
yarn test:ui

# Oppdater snapshots etter endringer
yarn test --update-snapshots
```

**Merk:** Når du endrer styling eller layout, må du oppdatere snapshots ved å kjøre `yarn test --update-snapshots` for å unngå at testene feiler.

### Visuelle tester i Docker (samme miljø som CI)

Nettlesere tegner skrift og kanter litt ulikt på macOS, Windows og Linux, så Playwright lagrer egne snapshots per operativsystem (`*-darwin.png` for macOS, `*-linux.png` for Linux). CI kjører på Linux og sammenligner mot `*-linux.png`. For å lage eller sjekke disse lokalt kjører vi testene i det offisielle Playwright Docker-imaget, som er det samme imaget CI bruker.

**Forutsetninger:** Kun Docker (f.eks. [Docker Desktop](https://www.docker.com/products/docker-desktop/), eller [Colima](https://github.com/abiosoft/colima) på macOS). På Windows må kommandoene kjøres i en WSL2-terminal. Du trenger ikke Node, Yarn eller Playwright-nettlesere for dette.

```bash
# Kjør visuelle tester mot Linux-snapshots
./scripts/test-visual-docker.sh

# Oppdater Linux-snapshots etter endringer i styling eller layout
./scripts/test-visual-docker.sh --update-snapshots

# Ekstra argumenter sendes videre til Playwright, f.eks. bare én nettleser
./scripts/test-visual-docker.sh --project=chromium
```

Har du allerede Yarn installert kan du bruke snarveiene `yarn test:docker` og `yarn test:docker:update`.

Når du endrer styling eller layout bør du oppdatere begge settene med snapshots:

1. `yarn test --update-snapshots` (macOS-snapshots)
2. `./scripts/test-visual-docker.sh --update-snapshots` (Linux-snapshots, brukes av CI)
3. Se over de endrede bildene i `tests/visual-regression.spec.js-snapshots/` før du committer.

**Merk:**
- Første kjøring laster ned imaget (ca. 3,5 GB) og installerer avhengigheter, så den tar noen minutter. Senere kjøringer går raskere.
- Containeren bruker egne Docker-volumer for `node_modules` og Yarn-cachen, så din lokale `node_modules` blir ikke endret.
- Forespørsler til eksterne tjenester (reCAPTCHA, Google Maps) blokkeres i alle Playwright-tester (`tests/fixtures.js`), så resultatet ikke avhenger av nettverket.
- På Apple Silicon kjøres imaget som `linux/amd64` (emulert) for å gi helt like bilder som CI.
- Versjonen i imaget (`mcr.microsoft.com/playwright:vX.Y.Z-noble`) må være lik `@playwright/test` i `package.json`. Ved oppgradering av Playwright må taggen oppdateres i både `scripts/test-visual-docker.sh` og `.github/workflows/pr-checks.yml`, og snapshots genereres på nytt.
- Hvis testene feiler i CI, kan du laste ned `playwright-report` fra workflow-kjøringen for å se forskjellene.
