library("adimpro")

# color depth of resulting images
depth <- 8
hmax <- 10

# read image with camera white balance and gamma correction
img0 <- read.image("CRW_2844_RT16.tif",compress=FALSE)
img<- img0

# generate spatially correlated noise
set.seed(1)
noise <- make.image(array(rnorm(img0$img[,,],32768,0.1*65535),dim(img0$img)),compress=FALSE)
noise <- awsimage(noise,hmax=1.5,aws=FALSE,compress=FALSE)
noise$img <- noise$img - mean(noise$img)
img$img <- img0$img + 2*noise$img
rm(noise)

img$img[img$img<0] <- 0
img$img[img$img>65535] <- 65535
img$img <- as.integer(img$img)
dim(img$img) <- c(img$dim,3)

show.image(img)
write.image(img,"example1-noisy.tif",depth=depth)

imghat <- awsimage(img, hmax=hmax, graph=TRUE,compress=FALSE)
write.image(imghat,"example1-smooth.tif",depth=depth)
res <- imghat$img - img0$img
mse <- sum(res^2)
cat("MSE local:",mse,"\n")
cat("MSE global:",sum(res^2) ,"\n")

ni <- extract.ni(imghat)
write.image(ni,"example1-ni.tif",depth=depth)

# bandwidth for kernel smoothing choosen to optimize L2-norm for whole image
if (TRUE) {
  for (h in seq(3.1,5.,0.1)) {
    imghat.gauss <- awsimage(img,hmax=h, aws=FALSE,compress=FALSE)
    res <- imghat.gauss$img - img0$img
    mse <- sum(res^2)
    cat("h",h,"MSE:",mse,"\n")
  }
}
imghat.gauss <- awsimage(img,hmax=4.4, aws =FALSE, graph=TRUE)
write.image(imghat.gauss,"example1-gauss-gl-opt.tif",depth=depth)

system("montage -tile 2x2 -geometry 1000x1000 -borderwidth 5 -frame 0 example1-noisy.tif example1-smooth.tif example1-gauss-gl-opt.tif example1-ni.tif fig1.png")

