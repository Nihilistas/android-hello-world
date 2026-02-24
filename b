#!/bin/sh

arch=$(sh CONFIGME arch)
sdkvers=$(sh CONFIGME sdkvers)
androidarch=$(sh CONFIGME androidarch)
androidlib=$(sh CONFIGME androidlib)
androidflags=$(sh CONFIGME androidflags)
buildarch=$(sh CONFIGME buildarch)

sdk=$(sh CONFIGME sdk)
ndk=$(sh CONFIGME ndk)
libs=$(sh CONFIGME libs)
sdkvers=$(sh CONFIGME sdkvers)

appname=android_hello_world
aapt=$sdk/build-tools/$sdkvers.0.0/aapt
zipalign=$sdk/build-tools/$sdkvers.0.0/zipalign
apksigner=$sdk/build-tools/$sdkvers.0.0/apksigner
clang=$ndk/toolchains/llvm/prebuilt/$buildarch/bin/$androidarch$sdkvers-clang
cflags="-DAPPNAME=\"$appname\" -DANDROID_FULLSCREEN -DANDROID -DANDROIDVERSION=$sdkvers -I$ndk/sysroot/usr/include -I$ndk/sysroot/usr/include/android -I$ndk/toolchains/llvm/prebuilt/darwin-x86_64/sysroot/usr/include -I$ndk/toolchains/llvm/prebuilt/darwin-x86_64/sysroot/usr/include/android -O0 -g -glldb -Wall -fPIC"

if [ "$1" = "--with-logs" ]; then
    cflags="$cflags -DLOGS"
fi
ldflags_platform="-L$libs -Wl,-Map=output.map,--build-id=sha1 -lm -lGLESv1_CM -lEGL -landroid -llog -lOpenSLES -shared -Wl,--export-dynamic -uANativeActivity_onCreate"
ldflags_game="-L$libs -lm -llog -shared"

TIMEFORMAT="Build took %R seconds"
time {
clear
rm -rf zipaligned.apk
rm -rf aapt.apk
rm -rf out.txt

mkdir -pv lib/$androidlib

# Compile .c files into .o files
$clang $cflags -c android_hello_world.c -o android_hello_world.o

# Link .o files into final .so 
$clang android_hello_world.o -o lib/$androidlib/libandroid_hello_world.so $ldflags_platform

$aapt package -f -F aapt.apk -I $sdk/platforms/android-$sdkvers/android.jar -M AndroidManifest.xml -S Sources/res -A Sources/assets -v --target-sdk-version $sdkvers >> out.txt
zip -D4r aapt.apk lib/$androidlib/libandroid_hello_world.so >> out.txt
if [ $arch != 64 ]
then
jarsigner -sigalg SHA1withRSA -digestalg SHA1 -verbose -keystore test.keystore -storepass storepass aapt.apk alias >> out.txt
fi
$zipalign -v 4 aapt.apk zipaligned.apk >> out.txt
$apksigner sign --key-pass pass:storepass --ks-pass pass:storepass --ks test.keystore zipaligned.apk >> out.txt

# Clean up object files
rm -f android_hello_world.o
}
