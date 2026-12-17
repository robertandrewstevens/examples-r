library("adimpro")

hmax <- 25

# the following two lines originally read RAW data
# however, since file size is 21MB we decided to save the interesting
# part as TIFF. Setting img$gamma = TRUE avoids gamma correction when
# creating the TIFF image.
#img <- read.raw("p1000082.raw")
#img <- clip.image(img,1779:2706,976:1905)
#img$gamma <- TRUE
#write.image(img,"p1000082.tif",depth=16)
img <- read.image("p1000082.tif")
img$gamma <- FALSE
# img contains the not gamma corrected image data


imghat.lin <- awsimage(img,hmax=hmax,ladjust=1.3,graph=TRUE)
ni.lin <- extract.ni(imghat.lin)
imghat.lin.part <- clip.image(imghat.lin,466:779,459:783)
ni.lin.part <- clip.image(ni.lin,466:779,459:783)

write.image(img,"example2-orig.tif",depth=8,color.par=list(gamma=2.0,bp=0.0125,brightness=2.0))
write.image(imghat.lin,"example2-smooth.tif",depth=8,color.par=list(gamma=2.0,bp=0.0125,brightness=2.0))
write.image(ni.lin.part,"example2-ni-lin.tif",depth=8)
write.image(imghat.lin.part,"example2-lin.tif",depth=8,color.par=list(gamma=2.0,bp=0.0125,brightness=2.0))

system("montage -tile 2x1 -geometry 928x930 -borderwidth 20 -frame 0 example2-orig.tif example2-smooth.tif fig2.png")



# constant variance model
imghat.const <- awsimage(img,hmax=hmax,varmodel="Constant",ladjust=1.3,graph=TRUE)
ni.const <- extract.ni(imghat.const)
imghat.const.part <- clip.image(imghat.const,466:779,459:783)
ni.const.part <- clip.image(ni.const,466:779,459:783)

write.image(ni.const.part,"example2-ni-const.tif",depth=8)
write.image(imghat.const.part,"example2-const.tif",depth=8,color.par=list(gamma=2.0,bp=0.0125,brightness=2.0))

system("montage -tile 2x2 -geometry 314x325 -borderwidth 10 -frame 0 example2-ni-const.tif example2-ni-lin.tif example2-const.tif example2-lin.tif fig3.png")






cat("table 5:",signif(imghat.lin$varc[1,],3),"\n")
cat("table 5:",signif(imghat.lin$varc[2,],3),"\n")

color.val <- matrix(c(1678,1069,1160,25028,18697,17250,1127,2665,6631,15257,2052,2083),3,4)

estvar <- matrix(0,3,5)
estvar[1,1:4] <- sqrt(imghat.lin$varc[1,1] + color.val[1,] * imghat.lin$varc[2,1] /65536)
estvar[2,1:4] <- sqrt(imghat.lin$varc[1,2] + color.val[2,] * imghat.lin$varc[2,2] /65536)
estvar[3,1:4] <- sqrt(imghat.lin$varc[1,3] + color.val[3,] * imghat.lin$varc[2,3] /65536)

estvar[,5] <- sqrt(imghat.const$var)

cat("table 4:",signif(estvar[,1],3),"\n")
cat("table 4:",signif(estvar[,2],3),"\n")
cat("table 4:",signif(estvar[,3],3),"\n")
cat("table 4:",signif(estvar[,4],3),"\n")
cat("table 4:",signif(estvar[,5],3),"\n")


cat("table 2:",signif(imghat.lin$scorr[,1],2),"\n")
cat("table 2:",signif(imghat.lin$scorr[,2],2),"\n")
cat("table 2:",signif(imghat.lin$scorr[,3],2),"\n")

cat("table 3:",signif(imghat.lin$chcorr,2),"\n")
