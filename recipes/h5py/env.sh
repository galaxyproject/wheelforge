# Don't restrict CIBW_BUILD to the Python versions missing on PyPI: uv doesn't combine
# the files of a release from different indexes, so with only cp315 wheels here
# `uv lock` downgrades h5py for the other Python versions.

# On Linux, HDF5 comes with the h5py manylinux images set in h5py's pyproject.toml.
# On macOS, build it the way h5py's CI does, with the HDF5 version in those images.
# HDF5_DIR is read by the HDF5 build script, by h5py's build and by its
# repair-wheel-command, which bundles HDF5 into the wheel.
if [ "$(uname)" = Darwin ]; then
    export HDF5_VERSION='2.2.0'
    export HDF5_DIR="/tmp/hdf5-${HDF5_VERSION}"
fi
export CIBW_BEFORE_ALL_MACOS='curl -fsSL -o /tmp/get_hdf5_if_needed.sh https://raw.githubusercontent.com/h5py/h5py/69b69734abd9d884fed9342c1cd30bcb3511d6a1/ci/get_hdf5_if_needed.sh && bash /tmp/get_hdf5_if_needed.sh'
# h5py's test command runs scripts from its ci/ folder, which is not in the sdist.
# Run the tests installed with the wheel instead, without the MPI ones (they need
# pytest-mpi and an MPI build) and the ones that need network access.
export CIBW_TEST_GROUPS=
export CIBW_TEST_REQUIRES='pytest'
export CIBW_TEST_COMMAND='pytest --pyargs h5py -m "not mpi and not network"'
