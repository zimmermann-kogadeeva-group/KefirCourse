#!/usr/bin/env bash
#SBATCH -t 1:00:00
#SBATCH --mem 32G
#SBATCH -N1
#SBATCH -c16

set -e

module load git git-lfs Nextflow/22.10.6

nanoclust_dir=$(mktemp --directory ./nanoclust.XXXXXXXX)
input_file="${1}"
output_dir="${2}"

git clone --branch wo_conda_cache https://git.embl.de/grp-zimmermann-kogadeeva/NanoCLUST.git ${nanoclust_dir}

mkdir -p CondaCache
path_to_condacache="$(pwd)/CondaCache/"
sed -i.bak "91i       cacheDir = '${path_to_condacache}'" ${nanoclust_dir}/nextflow.config

cd ${nanoclust_dir}

nextflow run main.nf \
    -profile conda \
    --umap_set_size 130000 \
    --cluster_sel_epsilon 0.25 \
    --min_cluster_size 50 \
    --reads "../${input_file}" \
    --db "db/16S_ribosomal_RNA" \
    --tax "db/taxdb" \
    --outdir "../${output_dir}$(basename ${input_file} | sed -e 's/\.fastq\.gz//')"

rm -rf ${nanoclust_dir}

