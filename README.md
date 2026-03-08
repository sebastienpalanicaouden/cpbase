# cpbase

> Copie propre d'une codebase — en respectant tous vos `.gitignore`.

`cpbase` est un outil CLI sans dépendances pour Ubuntu/Unix qui copie un projet en utilisant `git ls-files` pour exclure exactement les bons fichiers, en respectant tous les `.gitignore` imbriqués, comme git le fait nativement.

---

## Table des matières

- [Prérequis](#prérequis)
- [Installation](#installation)
  - [Méthode 1 — Clone GitHub](#méthode-1--clone-github)
  - [Méthode 2 — One-liner curl](#méthode-2--one-liner-curl)
  - [Méthode 3 — Manuel](#méthode-3--manuel)
- [Désinstallation](#désinstallation)
- [Utilisation](#utilisation)
  - [Syntaxe](#syntaxe)
  - [Options](#options)
  - [Exemples](#exemples)
- [Comment ça fonctionne](#comment-ça-fonctionne)
  - [Mode git ls-files](#mode-git-ls-files)
  - [Mode fallback rsync](#mode-fallback-rsync)
  - [Fichiers toujours exclus](#fichiers-toujours-exclus)
  - [Pas besoin de git add](#pas-besoin-de-git-add)
- [Cas d'usage](#cas-dusage)

---

## Prérequis

| Outil | Obligatoire | Usage |
|-------|-------------|-------|
| `bash` 4+ | ✅ oui | exécution du script |
| `rsync` | ✅ oui | copie des fichiers |
| `git` | recommandé | lecture des `.gitignore` imbriqués |
| `zip` | optionnel | uniquement pour `--zip` |

Sur la plupart des systèmes Ubuntu/Debian, `rsync` est déjà installé. Sinon :

```bash
sudo apt install rsync git zip
```

Sur macOS :

```bash
brew install rsync git zip
```

---

## Installation

### Méthode 1 — Clone GitHub

La méthode recommandée. Permet de recevoir les mises à jour facilement.

```bash
git clone https://github.com/yourname/cpbase.git
cd cpbase
bash install.sh
```

Le script `install.sh` installe `cpbase` dans `/usr/local/bin` (système entier) ou dans `~/.local/bin` si vous n'avez pas accès sudo.

### Méthode 2 — One-liner curl

Installe directement sans cloner le repo. Idéal pour configurer rapidement un nouveau serveur ou une nouvelle machine.

```bash
curl -fsSL https://raw.githubusercontent.com/yourname/cpbase/main/install.sh | bash
```

Ou avec `wget` :

```bash
wget -qO- https://raw.githubusercontent.com/yourname/cpbase/main/install.sh | bash
```

### Méthode 3 — Manuel

Si vous préférez contrôler l'installation vous-même :

```bash
# Télécharger le script
curl -fsSL https://raw.githubusercontent.com/yourname/cpbase/main/cpbase -o cpbase

# Rendre exécutable
chmod +x cpbase

# Déplacer dans votre PATH
sudo mv cpbase /usr/local/bin/cpbase

# Ou sans sudo, dans votre dossier local
mkdir -p ~/.local/bin
mv cpbase ~/.local/bin/cpbase

# Si ~/.local/bin n'est pas dans votre PATH, ajouter dans ~/.bashrc ou ~/.zshrc :
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Vérifier l'installation

```bash
cpbase --version
# cpbase v3.0.0

cpbase --help
```

---

## Désinstallation

```bash
# Si installé dans /usr/local/bin
sudo rm /usr/local/bin/cpbase

# Si installé dans ~/.local/bin
rm ~/.local/bin/cpbase
```

---

## Utilisation

### Syntaxe

```
cpbase [OPTIONS] <source> [destination]
```

- `source` — le dossier à copier (obligatoire)
- `destination` — où copier (optionnel, par défaut : `<source>_copy`)

### Options

| Option | Description |
|--------|-------------|
| `-e, --env` | Inclure les fichiers `.env` (exclus par défaut) |
| `-g, --git` | Inclure le dossier `.git` (exclu par défaut) |
| `-z, --zip` | Produire une archive `.zip` au lieu d'un dossier |
| `-x, --exclude DIR` | Exclure un dossier supplémentaire (répétable) |
| `-X, --exclude-file PAT` | Exclure un pattern de fichier supplémentaire (répétable) |
| `-n, --dry-run` | Aperçu sans rien copier |
| `-t, --tree` | Afficher l'arborescence après la copie |
| `-v, --verbose` | Afficher chaque fichier copié |
| `-h, --help` | Afficher l'aide |
| `--version` | Afficher la version |

### Exemples

**Copie basique** — respecte automatiquement le `.gitignore` :

```bash
cpbase ./mon-projet
# → crée ./mon-projet_copy
```

**Spécifier une destination :**

```bash
cpbase ./mon-projet ~/snapshots/mon-projet-propre
```

**Inclure les fichiers `.env` :**

```bash
cpbase --env ./mon-projet
```

**Inclure l'historique `.git` :**

```bash
cpbase --git ./mon-projet
```

**Produire un fichier zip :**

```bash
cpbase --zip ./mon-projet
# → crée ./mon-projet_copy.zip

cpbase --zip ./mon-projet ~/Desktop/envoi.zip
# → crée ~/Desktop/envoi.zip
```

**Combiner les options :**

```bash
# Zip avec .env inclus
cpbase --zip --env ./mon-projet

# Zip avec .git inclus
cpbase --zip --git ./mon-projet
```

**Aperçu sans copier (dry-run) :**

```bash
cpbase --dry-run ./mon-projet

# Avec arborescence
cpbase --dry-run --tree ./mon-projet
```

**Exclure des dossiers supplémentaires** (en plus du `.gitignore`) :

```bash
cpbase -x e2e -x fixtures ./mon-projet
```

**Exclure des patterns de fichiers supplémentaires :**

```bash
cpbase -X "*.test.js" -X "*.spec.ts" ./mon-projet
```

**Mode verbose** — voir chaque fichier copié :

```bash
cpbase --verbose ./mon-projet
```

**Afficher l'arborescence après la copie :**

```bash
cpbase --tree ./mon-projet
```

---

## Comment ça fonctionne

### Mode git ls-files

Si le dossier source est un **repository git**, `cpbase` utilise :

```bash
git ls-files --cached --others --exclude-standard
```

- `--cached` → fichiers trackés (committés ou stagés)
- `--others` → fichiers non trackés
- `--exclude-standard` → en excluant tout ce qui est dans un `.gitignore`

Cette commande est exécutée par git lui-même, ce qui garantit une lecture **100% fidèle** de tous les `.gitignore` à chaque niveau du projet :

```
mon-projet/
├── .gitignore              ✅ lu
├── src/
│   └── .gitignore          ✅ lu
├── packages/
│   ├── api/
│   │   └── .gitignore      ✅ lu
│   └── web/
│       └── .gitignore      ✅ lu
```

La liste de fichiers résultante est transmise à `rsync --files-from` pour la copie physique.

### Mode fallback rsync

Si le dossier source **n'est pas un repo git**, `cpbase` bascule automatiquement sur `rsync` avec des exclusions par défaut intelligentes :

**Dossiers exclus :** `node_modules`, `vendor`, `build`, `dist`, `out`, `.next`, `.nuxt`, `__pycache__`, `.pytest_cache`, `venv`, `.venv`, `target`, `.gradle`, `.idea`, `.vscode`, `coverage`, `tmp`, `temp`, `.cache`, `Pods`, `.dart_tool`…

**Fichiers exclus :** `*.log`, `*.lock`, `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`, `composer.lock`, `*.pyc`, `*.class`, `*.o`, `*.so`, `.DS_Store`, `Thumbs.db`…

### Fichiers toujours exclus

Que vous soyez en mode git ou fallback, ces fichiers sont **toujours exclus** sauf si vous passez l'option correspondante :

| Fichier / dossier | Exclu par défaut | Option pour inclure |
|-------------------|------------------|---------------------|
| `.env`, `.env.*`, `.env.local` | ✅ | `--env` |
| `.git/` | ✅ | `--git` |

### Pas besoin de git add

`cpbase` voit **tous** les fichiers que git considère comme faisant partie du projet :

| État du fichier | Copié ? |
|-----------------|---------|
| Committé | ✅ oui |
| Stagé (`git add`) | ✅ oui |
| Nouveau, non stagé | ✅ oui |
| Ignoré par `.gitignore` | ❌ non |

Un fichier créé mais jamais passé dans `git add` sera quand même copié — car `--others --exclude-standard` capture tout ce qui n'est pas explicitement ignoré.

---

## Cas d'usage

**Préparer un contexte pour une IA (ChatGPT, Claude…)**
Copiez votre codebase sans `node_modules` ni artefacts de build pour la partager avec un LLM. Un projet Node.js passe typiquement de 200 Mo à 2 Mo.

**Snapshot avant un refactor**
Prenez une copie propre avant une grosse modification, sans le bloat des dépendances.

**Partager du code avec un collègue**
Envoyez un zip propre sans vos secrets `.env` ni votre historique git.

**Audit de sécurité**
Donnez à un auditeur externe uniquement le code source, sans credentials ni artefacts.

**Préparer un contexte Docker**
Réduisez le build context Docker en copiant seulement les fichiers sources nécessaires.
