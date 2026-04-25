####################################  1.hifiasm  ####################################
hifiasm -o /bat1/genome/bat1.fa -t 32 --ul ul_ONT.fq.gz --h1 hic.read1.fq.gz --h2 hic.read2.fq.gz HiFi-reads.fq.gz


####################################  2.hicup  ####################################
bowtie2-build /bat1/genome/bat1.fa bat1
hicup_digester --re1 'G^ATC,MboI' --genome bat1 /bat1/genome/bat1.fa
hicup --example 

##### hicup.conf #####
# the generated file is a config file 'hicup.conf',then configure the parameters
Outdir: /path/to/your/output_dir  
Threads: 32 
Bowtie2: /path/to/bin/bowtie2  
Index: /bat1/genome/bat1 # /path/to/genome_index(Without suffix)
Digest: /path/to/Digest_bat1_MboI_*.txt # macrorestriction map
Format: Sanger # Sanger/Illumina 1.9+ 
Longest: 800  
Shortest: 50 
Keep: 0 
##### hicup.conf #####

hicup --config hicup.conf 


####################################  3.juicer  ####################################
bwa index /bat1/genome/bat1.fa
samtools faidx /bat1/genome/bat1.fa

### to get the file /bat1/genome/bat1_MboI.txt
python /root/juicer/misc/generate_site_positions.py MboI bat1 /bat1/genome/bat1.fa  

### the fastq files are in the root of /bat1/juicer/fastq
/root/juicer/scripts/juicer.sh -z /bat1/genome/bat1.fa -d /bat1/juicer/ -s MboI -a 'bat1' -y /bat1/genome/bat1_MboI.txt -p /bat1/genome/bat1.chr.sizes -D /root/juicer/


####################################  4.3d-DNA  ####################################

/root/3d-dna/run-asm-pipeline.sh -r 2 /bat1/genome/bat1.fa /bat1/juicer/aligned/merged_nodups.txt &> log.txt &

/root/3d-dna/run-asm-pipeline-post-review.sh -r genome.review.assembly /bat1/genome/bat1.fa /bat1/juicer/aligned/merged_nodups.txt


####################################  5.gapcloser  ####################################
tgsgapcloser --scaff  genome.review.assembly_HiC.fasta --reads  ul_ONT.fq.gz --output bat_gapcloser --racon /root/tgsgapcloser/bin 1>pipe.log 2>pipe.err
