set -eu
apk add --no-cache libbz2 libffi libgcc ncurses-libs libintl libexpat zlib unzip
if ! test -e /usr/lib/libtinfow.so.6; then ln -s libncursesw.so.6 /usr/lib/libtinfow.so.6; fi
runtime="./pypy$PY-c"
ldd "$runtime"
"$runtime" -c 'import sys, _imp; print(sys.version, _imp.extension_suffixes())'
"$runtime" -m sysconfig --generate-posix-vars
dir=$(cat pybuilddir.txt)
cp "$dir"/_sysconfigdata_*.py lib-python/3/
"$runtime" -c 'import sysconfig; print(sysconfig.get_config_var("SOABI"),sysconfig.get_config_var("EXT_SUFFIX"))'
unzip -Z1 /probe/wheel/*.whl | grep '\.so$'
export PYTHONPATH="$(echo /probe/runtime/pip-*.whl)"
"$runtime" -m pip --isolated install --disable-pip-version-check --no-index --no-deps --target /tmp/test-wheel /probe/wheel/*.whl
cd /tmp
PYTHONPATH=/tmp/test-wheel "/probe/runtime/pypy$PY-c" -c 'import resvg_py; svg="<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"2\" height=\"3\"><rect width=\"2\" height=\"3\" fill=\"red\"/></svg>"; png=resvg_py.svg_to_bytes(svg_string=svg); assert png[:8] == b"\x89PNG\r\n\x1a\n" and png[16:24]==bytes.fromhex("0000000200000003"); print(resvg_py.__file__,len(png),png[16:24].hex())'
