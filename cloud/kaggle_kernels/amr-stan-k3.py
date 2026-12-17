import glob, os, shutil, subprocess, sys

print("=== Kaggle Python->R Stan wrapper v2 | IDs: [169, 170, 171, 172] ===", flush=True)
matches = glob.glob("/kaggle/input/**/kaggle_stan_isci.R", recursive=True)
print("Found worker script:", matches, flush=True)
if not matches:
    for root, dirs, files in os.walk("/kaggle/input"):
        print("  ", root, files, flush=True)
    sys.exit(2)

in_dir = os.path.dirname(matches[0])
print("Using input_dir:", in_dir, flush=True)

r_cmd = f'source("{in_dir}/kaggle_stan_isci.R"); run_kaggle_stan_batch(c(169, 170, 171, 172), input_dir="{in_dir}")'
rc = subprocess.run(["Rscript", "-e", r_cmd]).returncode
print(f"=== Rscript exited with rc={rc} ===", flush=True)
sys.exit(rc)
