#!/bin/bash
#
# This script configures a complete LLM tuning environment inside WSL.
# It will safely skip steps that are already completed.
#
# Run with: bash ./setup.sh
#

set -e

echo "--- 1/6: Updating Ubuntu & Installing Dependencies ---"
sudo apt-get update
sudo apt-get upgrade -y
sudo apt-get install -y wget nano software-properties-common

# Fix for Nsight/CUDA dependencies on newer Ubuntu
echo "Adding universe repository for libtinfo5..."
sudo add-apt-repository universe -y # Add -y for non-interactive
sudo apt-get update
sudo apt-get install -y libtinfo5

echo "--- 2/6: Installing NVIDIA CUDA Toolkit for WSL ---"
# Check if CUDA is already installed by checking the nvcc binary
if [ -f "/usr/local/cuda-12.1/bin/nvcc" ]; then
    echo "CUDA 12.1 toolkit already installed. Skipping."
else
    echo "Installing CUDA Toolkit..."
    wget https://developer.download.nvidia.com/compute/cuda/repos/wsl-ubuntu/x86_64/cuda-wsl-ubuntu.pin
    sudo mv cuda-wsl-ubuntu.pin /etc/apt/preferences.d/cuda-repository-pin-600
    wget https://developer.download.nvidia.com/compute/cuda/12.1.1/local_installers/cuda-repo-wsl-ubuntu-12-1-local_12.1.1-1_amd64.deb
    sudo dpkg -i cuda-repo-wsl-ubuntu-12-1-local_12.1.1-1_amd64.deb
    sudo cp /var/cuda-repo-wsl-ubuntu-12-1-local/cuda-*-keyring.gpg /usr/share/keyrings/
    sudo apt-get update
    sudo apt-get -y install cuda-toolkit-12-1
    rm cuda-repo-wsl-ubuntu-12-1-local_12.1.1-1_amd64.deb
fi

echo "--- 3/6: Installing/Checking Miniconda ---"
# Check if Miniconda is already installed
if [ -d "$HOME/miniconda3" ]; then
    echo "Miniconda directory already exists. Skipping installation."
else
    echo "Downloading Miniconda..."
    wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda.sh
    echo "Installing Miniconda..."
    bash ~/miniconda.sh -b -p $HOME/miniconda3
    rm ~/miniconda.sh
fi

# Add conda to PATH for this script's context
export PATH="$HOME/miniconda3/bin:$PATH"

echo "--- 4/6: Configuring Conda (for fish and bash) ---"
# This is idempotent and safe to run again
$HOME/miniconda3/bin/conda init bash
$HOME/miniconda3/bin/conda init fish

# Set strict channel priority to prevent future ClobberErrors
$HOME/miniconda3/bin/conda config --set channel_priority strict
$HOME/miniconda3/bin/conda config --add channels conda-forge
$HOME/miniconda3/bin/conda config --add channels pytorch
$HOME/miniconda3/bin/conda config --add channels nvidia

echo "--- 5/6: Creating and Installing Unsloth Environment ---"
ENV_NAME="unsloth_env"

# Check if the environment already exists
if $HOME/miniconda3/bin/conda env list | grep -q $ENV_NAME; then
    echo "Conda environment '$ENV_NAME' already exists. Skipping creation."
else
    echo "Creating Conda environment: $ENV_NAME"
    $HOME/miniconda3/bin/conda create -n $ENV_NAME python=3.10 -y
fi

# Install Unsloth + PyTorch for CUDA 12.1
echo "Installing/Updating Unsloth... this may take a few minutes."
# We run this even if the env exists to ensure all packages are installed.
$HOME/miniconda3/bin/conda run -n $ENV_NAME pip install "unsloth[conda-torch-cuda-12.1]"

echo "--- 6/6: Creating Jupyter Kernel for VS Code ---"
# This is idempotent and safe to run again
$HOME/miniconda3/bin/conda run -n $ENV_NAME pip install ipykernel
$HOME/miniconda3/bin/conda run -n $ENV_NAME python -m ipykernel install --user --name=$ENV_NAME --display-name="Python ($ENV_NAME)"

echo "---"
echo "---"
echo "✅ COMPLETE: Your Unsloth environment is ready!"
echo "---"
echo ""
echo "!!! IMPORTANT NEXT STEP !!!"
echo "You must CLOSE and REOPEN your WSL terminal to continue."
echo ""
echo "After reopening, activate the environment with:"
echo "conda activate $ENV_NAME"
echo ""
echo "In VS Code, reload the window and select the 'Python ($ENV_NAME)' kernel."

