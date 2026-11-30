#!/bin/bash

# Detect repo vs git submodule workspace
# repo mode: release.sh is at <workspace>/AVP/release/
# submodule mode: release.sh is at <workspace>/release/
scriptdir="$(cd "$(dirname "$0")" && pwd)"
if [ -d "$scriptdir/../../.repo" ]; then
    # repo mode: go up two levels to workspace root
    prefix="$(cd "$scriptdir/../.." && pwd)"
    avp=$prefix/AVP
else
    # submodule mode: go up one level to workspace root
    prefix="$(cd "$scriptdir/.." && pwd)"
    avp=$prefix
fi

#version=$1
version=$(grep " versionName = '" $prefix/Video/build.gradle | sed "s/^.*versionName = '\([0-9\.]*\)'.*$/\1/g")
major=$(echo $version | cut -d. -f1)
minor=$(echo $version | cut -d. -f2)
patch=$(echo $version | cut -d. -f3)
echo version ${major}.${minor}.${patch}

case `uname` in
  Linux)
    export CORES=$((`nproc`+1))
  ;;
  Darwin)
    # assumes brew install coreutils in order to support readlink -f on macOS
    export CORES=$((`sysctl -n hw.logicalcpu`+1))
  ;;
esac

cd $avp

echo "Uploading release v${version} to github..."

cd $prefix/Video
bdir=$prefix/Video/build/outputs/apk/noamazon/release
mkdir -p $bdir

ret=0
./gradlew -Poneapk -PbugReport -Psponsor -PadultScrape aNR --parallel --max-workers=${CORES} && ret=1
echo "build result: $ret"
if [ "$ret" == "1" ]
then
  $avp/release/gen-manifest.sh > $bdir/manifest.xml
  cd $avp/release
  ls $bdir
  echo uploading
  ./push.py "v${version}" "v${version} release" $bdir

  # Generate a changelog comparing this release to the previous one and use it
  # as the release message. Requires gh and claude (see makechangelog.sh).
  rm -f release.txt
  if ./makechangelog.sh "v${version}" && [ -s release.txt ]; then
    echo "Updating release v${version} with generated changelog..."
    gh release edit "v${version}" -R nova-video-player/aos-AVP --notes-file release.txt \
      || echo "Warning: failed to update release with generated changelog"
  else
    echo "Warning: could not generate changelog; keeping default release notes"
  fi
fi
