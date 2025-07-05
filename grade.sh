#!/bin/zsh

results=`python3 -m pytest pattern_gen`
failed=`echo $results | grep -oE "[0-9]+ failed" | cut -d' ' -f1`
passed=`echo $results | grep -oE "[0-9]+ passed" | cut -d' ' -f1`
pattern_grade=$((passed*30/(passed+failed)))

make clean
make run TEST=token_bucket RUN_CYCLES=4096
dat1=`diff data/token_bucket_golden.hex sim/output.hex | wc -l`

make clean
make run TEST=token_bucket RUN_CYCLES=4096 DATA_FILE=delay_simple.hex
dat2=`diff data/token_bucket_simple_golden.hex sim/output.hex | wc -l`

make clean
make run TEST=client RUN_CYCLES=4096
LC_ALL=C sort sim/output.hex > sim/sorted_out.hex
dat3=`diff --strip-trailing-cr data/client_golden.hex sim/sorted_out.hex | wc -l`

make clean
make run TEST=client RUN_CYCLES=4096 DATA_FILE=delay_simple.hex
LC_ALL=C sort sim/output.hex > sim/sorted_out.hex
dat4=`diff --strip-trailing-cr data/client_golden_simple.hex sim/sorted_out.hex | wc -l`

if [[ $dat1 -gt 0 ]]; then dat1=0 else dat1=20; fi
if [[ $dat2 -gt 0 ]]; then dat2=0 else dat2=15; fi
if [[ $dat3 -gt 0 ]]; then dat3=0 else dat3=20; fi
if [[ $dat4 -gt 0 ]]; then dat4=0 else dat4=15; fi

echo GRADE,$pattern_grade,$dat1,$dat2,$dat3,$dat4

