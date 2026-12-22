#!/bin/sh
set -e

# compile for version
make
if [ $? -ne 0 ]; then
    echo "make error"
    exit 1
fi

wj_version=`./bin/wjs --version`
echo "build version: $wj_version"

# cross_compiles
make -f ./Makefile.cross-compiles

rm -rf ./release/packages
mkdir -p ./release/packages

os_all='linux windows darwin freebsd openbsd android'
arch_all='386 amd64 arm arm64 mips64 mips64le mips mipsle riscv64 loong64'
extra_all='_ hf'

cd ./release

for os in $os_all; do
    for arch in $arch_all; do
        for extra in $extra_all; do
            suffix="${os}_${arch}"
            if [ "x${extra}" != x"_" ]; then
                suffix="${os}_${arch}_${extra}"
            fi
            wj_dir_name="wj_${wj_version}_${suffix}"
            wj_path="./packages/wj_${wj_version}_${suffix}"

            if [ "x${os}" = x"windows" ]; then
                if [ ! -f "./wjc_${os}_${arch}.exe" ]; then
                    continue
                fi
                if [ ! -f "./wjs_${os}_${arch}.exe" ]; then
                    continue
                fi
                mkdir ${wj_path}
                mv ./wjc_${os}_${arch}.exe ${wj_path}/wjc.exe
                mv ./wjs_${os}_${arch}.exe ${wj_path}/wjs.exe
            else
                if [ ! -f "./wjc_${suffix}" ]; then
                    continue
                fi
                if [ ! -f "./wjs_${suffix}" ]; then
                    continue
                fi
                mkdir ${wj_path}
                mv ./wjc_${suffix} ${wj_path}/wjc
                mv ./wjs_${suffix} ${wj_path}/wjs
            fi  
            cp ../LICENSE ../NOTICE ${wj_path}
            cp -f ../conf/wjc.toml ${wj_path}
            cp -f ../conf/wjs.toml ${wj_path}

            # packages
            cd ./packages
            if [ "x${os}" = x"windows" ]; then
                zip -rq ${wj_dir_name}.zip ${wj_dir_name}
            else
                tar -zcf ${wj_dir_name}.tar.gz ${wj_dir_name}
            fi  
            cd ..
            rm -rf ${wj_path}
        done
    done
done

cd -
