#!/bin/bash
#SBATCH --account=csstaff
#SBATCH --job-name=pplx-test-clariden
#SBATCH --time=01:00:00
#SBATCH --nodes=4
#SBATCH --ntasks-per-node=1
## SBATCH --output=slurm-%x-%j.log
#SBATCH --output=%x.log
#SBATCH --uenv=pytorch/v2.8.0:rc9@daint:/user-environment
#SBATCH --view=default

export CUDA_CACHE_DISABLE=1
export NCCL_DEBUG=INFO
export NCCL_NET="AWS Libfabric"
export NCCL_NET_GDR_LEVEL=PHB
export NCCL_CROSS_NIC=1
export FI_CXI_DEFAULT_CQ_SIZE=131072
export FI_CXI_DEFAULT_TX_SIZE=32768
export FI_CXI_DISABLE_HOST_REGISTER=1
export FI_CXI_RX_MATCH_MODE=software
export FI_MR_CACHE_MONITOR=userfaultfd

srun -ul build/all_to_all/bench_all_to_all
