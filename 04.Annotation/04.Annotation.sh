######################### 01.TE annotation ################
############ RepeatMasker annotation ############
/program/RepeatMasker/RepeatMasker -nolow -no_is -norna -parallel 3 -lib /program/RepeatMasker/Libraries/RepeatMasker.lib bat_T2T.asm.chr1.fa 1> bat_T2T.asm.chr1.log 2> bat_T2T.asm.chr1.err


############ RepeatModeler annotation ############
/program/RepeatModeler-2.0.1/BuildDatabase -engine ncbi -name output/RepeatModeler/T2Tbat  bat_T2T.asm.fa 
/program/RepeatModeler-2.0.1/RepeatModeler -database output/RepeatModeler/T2Tbat -pa 30 > output/RepeatModeler/run.out
### output/RepeatModeler/T2Tbat-families.fa is the result file of RepeatModeler
/program/RepeatMasker/RepeatMasker -nolow -no_is -norna -parallel 3 -lib output/RepeatModeler/T2Tbat-families.fa bat_T2T.asm.chr1.fa 1> bat_T2T.asm.chr1.log 2> bat_T2T.asm.chr1.err


############ Proteinmask annotation ############
/program/RepeatMasker/RepeatProteinMask -noLowSimple -pvalue 0.0001 -engine wublast bat_T2T.asm.chr1.fa


############ TRF annotation ############
program/TRF-master/build/src/trf bat_T2T.asm.chr1.fa 2 7 7 80 10 50 2000 -d -h


############ Segmental duplication (SD)  ############
samtools faidx T2T.sm.fa
/program/bin/biser -o SD -t 1 T2T.sm.fa --max-error 20 --max-edit-error 10 --kmer-size 31 --gc-heap 150G

######################### 01.TE annotation ################



######################### 02.Gene annotation with braker3 ############
### the amino acid sequence file of the longest transcript for multi-species is 'bat.multi-species.pep'
### the RNA-seq mapping to the reference is 'bat.RNA-seq.bam'
perl /program/BRAKER-master/scripts/braker.pl --genome bat_T2T.asm.fa --prot_seq $dir/bat.multi-species.pep --bam $dir/bat.RNA-seq.bam --threads 30

