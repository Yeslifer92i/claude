#!/usr/bin/env bash
# ===================================================================
#  build.sh - Compile le projet et genere le .sof PUIS le .pof
# -------------------------------------------------------------------
#  Prerequis : Quartus Prime installe et dans le PATH
#              (quartus_sh, quartus_cpf).
#  Usage :     ./build.sh
#  Sortie :    output_files/blink.sof   (chargement RAM volatil)
#              output_files/blink.pof   (flash EPCS -> permanent)
# ===================================================================
set -euo pipefail

PROJECT="blink"
OUT="output_files"

# -- Reference du composant de flash serie EPCS attache au FPGA -------
# EP4CE6/EP4CE10  -> souvent EPCS16 ou EPCS4
# EP4CE15/EP4CE22 -> souvent EPCS16 / EPCS64
# >>> Mets ici la flash reellement presente sur ta carte <<<
EPCS_DEVICE="EPCS16"

echo ">> [1/2] Compilation complete (analyse, synthese, fit, assembleur, timing)..."
quartus_sh --flow compile "${PROJECT}"

echo ">> [2/2] Conversion ${PROJECT}.sof -> ${PROJECT}.pof (flash ${EPCS_DEVICE})..."
quartus_cpf -c \
    -d "${EPCS_DEVICE}" \
    -o auto_create_rpd=off \
    "${OUT}/${PROJECT}.sof" \
    "${OUT}/${PROJECT}.pof"

echo ""
echo ">> Termine."
echo "   SOF (volatil, JTAG direct) : ${OUT}/${PROJECT}.sof"
echo "   POF (permanent, flash EPCS): ${OUT}/${PROJECT}.pof"
