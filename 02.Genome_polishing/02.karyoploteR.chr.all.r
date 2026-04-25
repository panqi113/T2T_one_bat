library(karyoploteR)
library(RColorBrewer)
library(regioneR)

fai.data <- read.table("Bat.t2t.fa.len", header = FALSE)
my.data <- GRanges(seqnames = fai.data$V1, ranges = IRanges(start = c(1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1), end =fai.data$V2 ) )

pp <- getDefaultPlotParams(1)
pp$ideogramheight <- 1
pp$topmargin <- 10
pp$bottommargin <- 10
pp$data1outmargin <- 0
pp$leftmargin <- 0.12
pp$rightmargin <- 0.06

################### part0_Telo
duli <- read.table(file="Telo.bed", header=FALSE, sep="\t", stringsAsFactors=FALSE)
duli <- setNames(duli,  c("chr", "start", "end", "len", "col"))

################### part1_TE
te <- read.table(file="TE.sort.merge.len2.txt", header=FALSE, sep="\t", stringsAsFactors=FALSE)
te <- setNames(te, c("chr", "start", "end", "len", "rate"))
te.gr <- toGRanges(te[,c("chr", "start", "end", "len", "rate")])

################### part2_SD
gc <- read.table(file="SD.len2.stat", header=FALSE, sep="\t", stringsAsFactors=FALSE)
gc <- setNames(gc, c("chr", "start", "end", "len", "rate"))
sm <- gc

color.palette <- colorRampPalette(c("#DFEFF9","#5AB0FA"))(10)
sm$color <- color.palette[cut(sm$rate, breaks=10, labels=FALSE, include.lowest=TRUE)]

################### part3_PUR
pur <- read.table(file="PUR.unmap.50Kbp.txt", header=FALSE, sep="\t", stringsAsFactors=FALSE)
pur <- setNames(pur, c("chr", "start", "end"))

################### part4_gene
gen <- read.table(file="gene.sort.merge.len2.txt", header=FALSE, sep="\t", stringsAsFactors=FALSE)
gen <- setNames(gen, c("chr", "start", "end", "len", "rate"))
color.palette <- colorRampPalette(c("#FFFAEC","#f9d15d"))(20)
gen$color <- color.palette[cut(gen$rate, breaks=10, labels=FALSE, include.lowest=TRUE)]

################## part5_depth
dep <- read.table(file="3rd_bin_depth_stat.and_ont.txt", header=FALSE, sep="\t", stringsAsFactors=FALSE)
dep <- setNames(dep, c("chr", "start", "end", "hifi","ont"))
dep.gr <- toGRanges(dep[,c("chr", "start", "end", "hifi", "ont")])

pdf("karyotype.all12.pdf", width = 3.5, height = 9)

kp <- plotKaryotype(genome = my.data, plot.params = pp, lwd = 0.1)
kpAddBaseNumbers(kp, tick.dist = 10000000, minor.tick.len = 0,cex = 0.3, col = "black", side = "top")

kpRect(kp, chr=duli$chr, x0=duli$start, x1=duli$end, y0=0, y1=1, r0=0, r1=0.14, col=duli$col, border=NA)
kpLines(kp, data=te.gr, y=te.gr$rate, col="#b685d6",r0=0.15, r1=0.31, lwd=0.3)
kpRect(kp, chr=sm$chr, x0=sm$start, x1=sm$end, y0=0, y1=1, r0=0.33, r1=0.48, col=sm$color, border=NA)
kpRect(kp, chr=pur$chr, x0=pur$start, x1=pur$end, y0=0, y1=1, r0=0.49, r1=0.59, col="#666666", border=NA)
kpRect(kp, chr=gen$chr, x0=gen$start, x1=gen$end, y0=0, y1=1, r0=0.6, r1=0.76, col=gen$color, border=NA)


#kpPlotRibbon(kp, data=dep.gr, ymin = 0, ymax = 120, y0 = 0, y1=dep.gr$hifi, col="#4682B4", border=NA, r0=0.62,r1=0.82)
#kpPlotRibbon(kp, data=dep.gr, ymin = 0, ymax = 120, y0 = dep.gr$hifi, y1=dep.gr$ont, col="#B0C4DE", border=NA, r0=0.62,r1=0.82)
#kpAxis(kp, ymin = 0, ymax = 120, r0 = 0.62, r1 = 0.82)
dev.off()
