#!/bin/bash
#SBATCH --account=csstaff
#SBATCH --job-name=pplx-test
#SBATCH --time=00:30:00
#SBATCH --nodes=32
#SBATCH --ntasks-per-node=1
#SBATCH --output=%x_32.log
#SBATCH --uenv=pytorch/v2.8.0:rc14:/user-environment
#SBATCH --view=default

srun -ul --mpi=pmi2 bash -c "
NVSHMEM_DISABLE_CUDA_VMM=1 \
NVSHMEM_SYMMETRIC_SIZE=4G \
NVSHMEM_REMOTE_TRANSPORT=libfabric \
MASTER_ADDR=\$(scontrol show hostnames \$SLURM_JOB_NODELIST | head -n 1) \
MASTER_PORT=62000 \
NODE_RANK=\${SLURM_NODEID:-0} \
WORLD_SIZE=\$(( 4 * ${SLURM_NNODES:-1} )) \
WORLD_LOCAL_SIZE=4 \
.venv_14/bin/python -m tests.bench_all_to_all
"

