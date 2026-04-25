######################### The DNA methylation reads mapping to reference with Bismark ############
### the reference in the root of /root/methylation
/Bismark-0.22.3/bismark_genome_preparation --path_to_aligner /program/bowtie2-2.5.4-sra-linux-x86_64/ /root/methylation --verbose /root/methylation/log

/Bismark-0.22.3/bismark --bowtie2 -N 1 -L 20 --quiet --un --ambiguous --parallel 10 -o /root/methylation/result/ /root/methylation -1 /RawData/2020072228LiA_1.fq.gz -2 /RawData/2020072228LiA_2.fq.gz

/Bismark-0.22.3/deduplicate_bismark --bam /root/methylation/result/2020072228LiA_1_bismark_bt2_pe.bam --output_dir /root/methylation/result/

/Bismark-0.22.3/bismark_methylation_extractor --gzip --bedGraph --buffer_size 100G /root/methylation/result/2020072228LiA_1_bismark_bt2_pe.deduplicated.bam --output /root/methylation/result/


######################### construct heatmaps with StainedGlass #########################
snakemake/bin/snakemake --cores 36 cooler
snakemake/bin/snakemake --cores 36 make_figures

#### the content of /program/StainedGlass/config/config.yaml
sample: bat
fasta: /program/StainedGlass/config/chrX.fa
window: 10000
nbatch: 10
alnthreads: 10
mm_f: 10000
tempdir: temp


#########################  Satellite Repeat Finder (SRF)  #########################
/program/KMC3.2.4/bin/kmc -fm -k151 -t16 -ci4 -cs100000 chrX.fa count.kmc tmp_dir
/program/KMC3.2.4/bin/kmc_dump count.kmc count.txt

/program/srf/srf -p prefix count.txt > srf.fa
/program/srf/srfutils.js enlong srf.fa > srf.enlong.fa

/program/cactus-bin-v1.3.0/bin/minimap2 -c -N1000000 -f1000 -r100,100 -t16 srf.enlong.fa chrX.fa > srf.paf
/program/srf/srfutils.js paf2bed srf.paf > srf.bed


#########################  telomere identification with seqtk  #########################

/program/seqtk/seqtk telo T2T.sm.fa 1> telo.bed 2> telo.count
