#!/usr/bin/env bash
# Crea etiquetas, hito e issues en TU repositorio usando la CLI de GitHub (gh).
# Uso: gh auth login   (lo haces tu)
#      bash crear_issues.sh TU-USUARIO/agile-final-project
set -euo pipefail
REPO="${1:?Uso: bash crear_issues.sh usuario/repositorio}"

gh label create "mejora"        --repo "$REPO" --color 0E8A16 --force
gh label create "deuda tecnica" --repo "$REPO" --color D93F0B --force
gh api "repos/$REPO/milestones" -f title="Sprint 1" -f description="Primer sprint del proyecto" >/dev/null || true

python3 - "$REPO" <<'EOF'
import csv, subprocess, sys
repo = sys.argv[1]
for r in csv.DictReader(open("historias_usuario.csv", encoding="utf-8")):
    body = (f"{r['Historia de usuario']}\n\n## Criterios de aceptacion\n"
            f"{r['Criterios de aceptacion (Gherkin)']}\n\n"
            f"**Estimacion:** {r['Estimacion']} puntos\n**Columna:** {r['Columna']}")
    subprocess.run(["gh", "issue", "create", "--repo", repo, "--title", r["Titulo"],
                    "--body", body, "--label", r["Etiquetas"], "--milestone", r["Hito"],
                    "--assignee", "@me"], check=True)
EOF
