import subprocess

print("Running Icarus Verilog compilation and simulation...")
subprocess.run(["iverilog", "-o", "spi_sim.out", "spi_regs.v", "spi_core.v", "spi_master_top.v", "spi_tb.v"], check=True)
result = subprocess.run(["vvp", "spi_sim.out"], capture_output=True, text=True, check=True)

print(result.stdout.strip())

if "FAIL" in result.stdout or result.stdout.count("PASS") < 2:
    print("VERIFICATION STATUS: FAILED")
    exit(1)
else:
    print("VERIFICATION STATUS: ALL TESTS PASSED")
