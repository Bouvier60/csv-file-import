
<#
.SYNOPSIS
    Import de fichiers à partir d'un CSV.

.DESCRIPTION
    Copie des fichiers vers une arborescence de destination
    en conservant les dates et attributs.

    Le CSV doit contenir deux colonnes :
    - Chemin origine
    - Destination

    Séparateur : point-virgule (;)

    Un rapport d'import est généré automatiquement.
#>
# ============================
# Paramètres
# ============================
$csvFile = "J:\chemin\donnees.csv"
$destinationRoot = "E:\chemin"
$rapportFile = "J:\chemin\rapport_import.txt"

# ============================
# Initialisation du rapport
# ============================
"Rapport d'import - $(Get-Date)" | Out-File $rapportFile -Encoding UTF8
"==============================" | Add-Content $rapportFile -Encoding UTF8

# ============================
# Import du CSV
# ============================
$rows = Import-Csv -Path $csvFile -Delimiter ';'

foreach ($row in $rows) {

    $sourcePath  = $row.'Chemin origine'
    $destPath    = $row.'Destination'

    # Vérifier source existante
    if (-not (Test-Path $sourcePath)) {
        Add-Content $rapportFile "ERREUR : Introuvable -> $sourcePath"
        continue
    }

    # Extraire composants de destination
    $destinationDir  = Split-Path $destPath -Parent
    $destinationFile = Split-Path $destPath -Leaf

    # Si la colonne destination ne contient PAS de fichier, on utilise le nom du fichier source
    if ($destinationFile -eq "") {
        $destinationFile = Split-Path $sourcePath -Leaf
    }

    # Construire dossier final complet
    if ($destinationDir -eq "") {
        $targetDir = $destinationRoot
    } else {
        $targetDir = Join-Path $destinationRoot $destinationDir
    }

    # Créer le dossier de destination si nécessaire
    if (-not (Test-Path $targetDir)) {
        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    }

    # COPIE avec conservation des métafonnées dates
    robocopy (Split-Path $sourcePath -Parent) $targetDir $destinationFile /COPY:DAT /DCOPY:T /R:0 /W:0 | Out-Null

    Add-Content $rapportFile "OK : $sourcePath --> $targetDir\$destinationFile"
}

Write-Host "Copie terminée. Rapport : $rapportFile"