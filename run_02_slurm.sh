#!/bin/bash
#SBATCH --account=csstaff
#SBATCH --job-name=pplx-test
#SBATCH --time=00:30:00
#SBATCH --nodes=2
#SBATCH --ntasks-per-node=4
#SBATCH --output=%x_02.log
#SBATCH --uenv=pytorch/v2.8.0:rc14:/user-environment
#SBATCH --view=default

srun -ul --mpi=pmi2 bash -c "
NVSHMEM_DEBUG=TRACE \
FI_LOG_LEVEL=debug \
NVSHMEM_DISABLE_CUDA_VMM=1 \
NVSHMEM_SYMMETRIC_SIZE=4G \
NVSHMEM_REMOTE_TRANSPORT=libfabric \
MASTER_ADDR=\$(scontrol show hostnames \$SLURM_JOB_NODELIST | head -n 1) \
MASTER_PORT=29500 \
RANK=\${SLURM_PROCID} \
LOCAL_RANK=\${SLURM_LOCALID} \
NODE_RANK=\${SLURM_NODEID} \
WORLD_SIZE=\${SLURM_NTASKS} \
WORLD_LOCAL_SIZE=\${SLURM_NTASKS_PER_NODE:-4} \
.venv_14/bin/python -m tests.bench_all_to_all
"

