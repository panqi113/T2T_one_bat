############ mapping long reads using minimap2 ############
minimap2 -ax map-hifi -t 15 asm.fa.gz hifi.fasta.gz | samtools sort -o hifi.map.sort.bam -
samtools view hifi.map.sort.bam -u | bamdst -p bat.bin.50Kb.bed -o /output/coverage/ -


############ mapping short reads using bwa ############
bwa index -p T2T.asm.fa T2T.asm.fa
bwa mem -t 20 -M -R '@RG\tID:T2T\tSM:T2T\tLB:WGS\tPL:Illumina' T2T.asm.fa sr.R1.clean.fastq.gz sr.R2.clean.fastq.gz > short_read.T2T.bwa.sam
gatk --java-options '-Xmx70g' SortSam  -I short_read.T2T.bwa.sam -O short_read.T2T.sorted.bam -SO coordinate --CREATE_INDEX true
gatk --java-options '-Xmx70g' MarkDuplicates -I short_read.T2T.sorted.bam -O short_read.T2T.sorted.dedup.bam -M short_read.T2T.dedup.metrics.txt -REMOVE_DUPLICATES false --TAGGING_POLICY All -MAX_FILE_HANDLES 1000 -MAX_SEQUENCES_FOR_DISK_READ_ENDS_MAP 1000
samtools index short_read.T2T.sorted.dedup.bam
bedtools coverage -a bat.bin.50Kb.bed -b short_read.T2T.sorted.dedup.bam -mean > bat.bin.50Kb.short_read.depth.bed


############ BUSCO evaluation (v6) with mammalia_odb10 ############
/busco-root/bin/busco -i T2T.asm.fa -c 20 -o result_odb10 -m geno -l /busco-root/bin/busco_downloads/lineages/mammalia_odb10  --offline


############ Quality values (QV) ############
/root/merqury/bin/meryl k=17 count output read1.meryl CL100153971_L02_read_1.fq.gz
/root/merqury/bin/meryl k=17 count output read2.meryl CL100153971_L02_read_2.fq.gz
/root/merqury/bin/meryl union-sum output all.meryl read*.meryl
/root/merqury/merqury.sh all.meryl T2T.asm.fa output/result


############ MUMmer alignment ############
/mummer-4.0.0rc1/nucmer -t 2 -p /map/chrX /T2T/chr/chrX.fa /stLFR+Hi-C/chr/chr10.fa
/mummer-4.0.0rc1/delta-filter -r -q /map/chrX.delta > /map/chrX.filt.delta
/mummer-4.0.0rc1/show-coords /map/chrX.filt.delta > /map/chrX.filt.coords
Rscript /root/SomeScript/AlignmentDotPlot.R -t mummer -i chrX.filt.coords -r T2T -q HiC+stlFR -o chrX




