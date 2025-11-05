#!/bin/bash
#SBATCH --account=csstaff
#SBATCH --job-name=pplx-test
#SBATCH --time=00:10:00
#SBATCH --nodes=4
#SBATCH --ntasks-per-node=1
## SBATCH --output=slurm-%x-%j.log
#SBATCH --output=%x.log
#SBATCH --uenv=pytorch/v2.8.0:rc14:/user-environment
#SBATCH --view=default

#srun -ul bash -c "
##export NVSHMEM_BOOTSTRAP_PMI=PMI-2
##export NVSHMEM_REMOTE_TRANSPORT=none
#
#unset PYTHONPATH
#
#CUDA_CACHE_DISABLE=1 \
#NCCL_NET=\"AWS Libfabric\" \
#NCCL_NET_GDR_LEVEL=PHB \
#NCCL_CROSS_NIC=1 \
#FI_CXI_DEFAULT_CQ_SIZE=131072 \
#FI_CXI_DEFAULT_TX_SIZE=32768 \
#FI_CXI_DISABLE_HOST_REGISTER=1 \
#FI_CXI_RX_MATCH_MODE=software \
#FI_MR_CACHE_MONITOR=userfaultfd \
#NVSHMEM_DISABLE_CUDA_VMM=1 \
#NVSHMEM_SYMMETRIC_SIZE=2G \
#NVSHMEM_REMOTE_TRANSPORT=none \
#build_rc13/all_to_all/bench_all_to_all
#"

srun -ul --mpi=pmi2 bash -c "
NVSHMEM_DISABLE_CUDA_VMM=1 \
NVSHMEM_SYMMETRIC_SIZE=4G \
NVSHMEM_REMOTE_TRANSPORT=libfabric \
MASTER_ADDR=\$(scontrol show hostnames \$SLURM_JOB_NODELIST | head -n 1) \
MASTER_PORT=62000 \
NODE_RANK=\${SLURM_NODEID:-0} \
WORLD_SIZE=\$(( 4 * ${SLURM_NNODES:-1} )) \
WORLD_LOCAL_SIZE=4 \
.venv_14/bin/python  -m tests.bench_all_to_all
"


#srun --mpi=pmi2 -N1 -n4 bash -lc "
#export OMP_NUM_THREADS=1
#
## Slurm → Torch env mapping
#export RANK=\${SLURM_PROCID}
#export LOCAL_RANK=\${SLURM_LOCALID}
#export WORLD_SIZE=\${SLURM_NTASKS}
#export WORLD_LOCAL_SIZE=\${SLURM_NTASKS_PER_NODE}
#
#export MASTER_ADDR=\$(scontrol show hostnames \$SLURM_JOB_NODELIST | head -n1)
#export MASTER_PORT=62000
#
#export NVSHMEM_DISABLE_CUDA_VMM=1
#export NVSHMEM_SYMMETRIC_SIZE=4G
#export NVSHMEM_REMOTE_TRANSPORT=none
#
#export CUDA_CACHE_DISABLE=1
#export NCCL_NET=\"AWS Libfabric\"
#export NCCL_NET_GDR_LEVEL=PHB
#export NCCL_CROSS_NIC=1
#export FI_CXI_DEFAULT_CQ_SIZE=131072
#export FI_CXI_DEFAULT_TX_SIZE=32768
#export FI_CXI_DISABLE_HOST_REGISTER=1
#export FI_CXI_RX_MATCH_MODE=software
#export FI_MR_CACHE_MONITOR=userfaultfd
#
#.venv_14/bin/python -m tests.bench_all_to_all
#"

