#!/bin/sh
basepath=$(cd `dirname $0`; pwd)

framework_to_xcfamework(){
  cd ${basepath}/libs

  # Newer SDK drops ship a ready-made xcframework; nothing to rebuild.
  if [ -d ./$1.xcframework ]; then
    echo "Using prebuilt $1.xcframework"
    return 0
  fi

  if [ ! -d ./$1.framework ]; then
    echo "ERROR: neither $1.xcframework nor $1.framework found in ${basepath}/libs" >&2
    exit 1
  fi

  rm -rf ./iphoneos

  rm -rf ./iphonesimulator

  mkdir -p iphoneos && cp -rf $1.framework ./iphoneos/$1.framework
  mkdir -p iphonesimulator && cp -rf $1.framework ./iphonesimulator/$1.framework
  
  xcrun lipo -remove x86_64 ./iphoneos/$1.framework/$1 -o ./iphoneos/$1.framework/$1
  xcrun lipo -remove arm64 ./iphonesimulator/$1.framework/$1 -o ./iphonesimulator/$1.framework/$1
  
  xcodebuild -create-xcframework -framework ./iphoneos/$1.framework -framework ./iphonesimulator/$1.framework -output $1.xcframework

}

tar_frameworks(){
  cd ${basepath}/libs
  tar -czvf $1.tar $1
}

# Verify the simulator slice contains both arm64 and x86_64, and that the
# arm64 slice is a real simulator build (platform 7). iOS 27 simulators are
# arm64-only, so a missing arm64 slice breaks every simulator build.
check_xcframework(){
  cd ${basepath}/libs
  name=$1
  sim_bin=${name}.xcframework/ios-arm64_x86_64-simulator/${name}.framework/${name}
  dev_bin=${name}.xcframework/ios-arm64/${name}.framework/${name}

  if [ ! -f "${sim_bin}" ]; then
    echo "ERROR: ${sim_bin} not found" >&2
    exit 1
  fi
  if [ ! -f "${dev_bin}" ]; then
    echo "ERROR: ${dev_bin} not found" >&2
    exit 1
  fi

  sim_archs=`xcrun lipo -info "${sim_bin}"`
  case "${sim_archs}" in
    *arm64*) ;;
    *) echo "ERROR: ${sim_bin} has no arm64 slice: ${sim_archs}" >&2; exit 1 ;;
  esac
  case "${sim_archs}" in
    *x86_64*) ;;
    *) echo "ERROR: ${sim_bin} has no x86_64 slice: ${sim_archs}" >&2; exit 1 ;;
  esac

  if ! xcrun otool -arch arm64 -l "${sim_bin}" | grep -q "LC_BUILD_VERSION"; then
    echo "ERROR: ${sim_bin} arm64 slice is not a simulator build" >&2
    exit 1
  fi
  if ! xcrun otool -arch arm64 -l "${sim_bin}" | grep -A2 "LC_BUILD_VERSION" | grep -q "platform 7"; then
    echo "ERROR: ${sim_bin} arm64 slice platform is not iOS Simulator (7)" >&2
    exit 1
  fi

  echo "OK: ${name}.xcframework simulator slice: ${sim_archs}"
}

pack_lib(){
    dotnet clean $1
    dotnet restore $1
    rm -rf $1/bin
    rm -rf $1/obj
    
    dotnet pack -c Release $1/$2.csproj -p:NuspecFile=${basepath}/nuspec/$2.nuspec
    mv $1/bin/Release/$2*.nupkg ${basepath}/nupkg/
}

PWD=`pwd`

cd ${basepath}

rm -rf ./nupkg/
mkdir nupkg

framework_to_xcfamework FoxitPDFScanUI

check_xcframework FoxitRDK

check_xcframework uiextensionsDynamic

check_xcframework FoxitPDFScanUI

tar_frameworks FoxitRDK.xcframework

tar_frameworks uiextensionsDynamic.xcframework

tar_frameworks FoxitPDFScanUI.xcframework

pack_lib ${basepath}/Foxit.iOS/Foxit.iOS  Foxit.iOS

pack_lib ${basepath}/Foxit.iOS.UIExtensions/Foxit.iOS.UIExtensions  Foxit.iOS.UIExtensions

pack_lib ${basepath}/Foxit.iOS.Scanning.UI/Foxit.iOS.Scanning.UI  Foxit.iOS.Scanning.UI

cd ${PWD}
