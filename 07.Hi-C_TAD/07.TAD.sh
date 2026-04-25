####################################  1.Hi-C alignment and the genetation of hic suffix file  ####################################
bwa index /bat1/genome/bat1.fa
samtools faidx /bat1/genome/bat1.fa

### to get the file /bat1/genome/bat1_MboI.txt
python /root/juicer/misc/generate_site_positions.py MboI bat1 /bat1/genome/bat1.fa  
less bat1_MboI.txt | perl -e 'while(<>){chomp;@cut=split / /,$_;$n=@cut;$n--;print $cut[0]."\t$cut[-1]\n";}' > bat1.chr.sizes

### the fastq files are in the root of /bat1/juicer/fastq
### /bat1/juicer/fastq/sample_1_R1.fastq.gz
### /bat1/juicer/fastq/sample_1_R2.fastq.gz
/root/juicer/scripts/juicer.sh -z /bat1/genome/bat1.fa -d /bat1/juicer/ -s MboI -a 'bat1' -y /bat1/genome/bat1_MboI.txt -p /bat1/genome/bat1.chr.sizes -D /root/juicer/


####################################  2.interaction matrix  ####################################
/program/straw-master/C++/straw observed KR /hic/juicer/aligned/inter_30.hic $chr $chr BP 50000 > bat1.chr$chr.50k.bin
perl chr.add.chrID.Matrix.pl bat1.chr$chr.50k.bin chr$chr 50000 > bat1.chr$chr.50k.Matrix.bed
python /program/HiCPlotter-master/Utils/bedToMatrix.py bat1.chr$chr.50k.Matrix.bed  ### the output file is bat1.chr$chr.50k.Matrix.bed_matrix.txt


####################################  3.TAD using hicExplorer (resolution=50Kb)  ####################################
/hicexplorer/bin/hicConvertFormat --matrices /hic/juicer/aligned/inter_30.hic --outFileName chr5.50K.cool --inputFormat hic --outputFormat cool --chromosome chr5 --resolutions 50000  --chromosomeSizes chr.len
/hicexplorer/bin/hicConvertFormat --matrices chr5.50K.cool --outFileName chr5.50K.h5 --inputFormat cool --outputFormat h5 --chromosome chr5 --resolutions 50000  --chromosomeSizes chr.len
/hicexplorer/bin/hicFindTADs -m chr5.50K.h5 --outPrefix chr5.50K --correctForMultipleTesting fdr --step 50000 


####################################  4.TAD insulation scores  ####################################
perl self_script/chr.add_head.pl 187900000 50000 4 bat7 > chr4.header  ### generate the head file for cworld-dekker
perl /program/cworld-dekker/scripts/perl/addMatrixHeaders.pl -i bat7.chr4.50k.Matrix.bed_matrix.txt --xhf chr4.header --yhf chr4.header -o chr4.cworld
gzip -dc chr4.cworld.addedHeaders.matrix.gz > chr4.cworld.addedHeaders.matrix
perl /program/cworld-dekker/scripts/perl/matrix2insulation.pl --is 100000 --ids 50000 --o chr4 --i chr4.cworld.addedHeaders.matrix


###################################  5.compartment A/B using Juicer eigenvector (resolution=100Kb) ####################################
java -jar /juicer/CPU/common/juicer_tools.jar eigenvector -p KR /hic/juicer/aligned/inter_30.hic $chr BP 100000 /output/TAD/bat.eigen/$chr.eigen.txt


###################################  6.Loops using Juicer hiccups (resolution=5Kb) ####################################
java -jar /juicer/CPU/common/juicer_tools.jar hiccups --cpu -r 5000,10000 --ignore_sparsity /hic/juicer/aligned/inter_30.hic /output/TAD/bat1.all_hiccups_loops