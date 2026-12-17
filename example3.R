library("adimpro")

img <- read.raw("CRW_3284.crw")

img <- clip.image(img,735:1439,933:1507)
img <- rotate.image(img,90)

imghat.const <- awsimage(img,hmax=12,ladjust=1.3,graph=TRUE)

imghat.poly <- awspimage(img,hmax=20,degree=2,graph=TRUE)

write.image(img,"example3-orig.tif",depth=8)
write.image(imghat.const,"example3-const.tif",depth=8)
write.image(imghat.poly,"example3-quadr.tif",depth=8)

system("montage -tile 3x1 -geometry 575x705 -borderwidth 10 -frame 0 example3-orig.tif example3-const.tif example3-quadr.tif fig4.png")
