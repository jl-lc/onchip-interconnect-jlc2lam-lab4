from scipy.stats import normaltest
from scipy.stats import kstest
from scipy.stats import chisquare
from scipy.stats import norm

import pytest
import random

from patterns import PatternGenerator

@pytest.fixture
def generator():
    return PatternGenerator(4, 4, 2, 2)

#Not pytest mark parametrizing so we can equally weight all tests :)

def test_random():
    gen = PatternGenerator(16, 16, 4, 4)

    #for keeping track of frequencies x occurrences and y occurrences
    counts_x = [0 for i in range(16)]
    counts_y = [0 for i in range(16)]

    #could also do 
    counts_pair = [0 for i in range(16*16)]

    for i in range(16*16*60):
        x, y = gen.random(0, 0)

        counts_x[x] += 1
        counts_y[y] += 1
        counts_pair[y*16 + x] += 1

        assert x >= 0 and x < 16
        assert y >= 0 and y < 16

    expected_frequency = [16*60 for i in range(16)]
    expected_frequency_pair = [60 for i in range(16*16)]

    # Perform the Chi-Square test
    chi2_stat, p_value = chisquare(counts_x, expected_frequency)
    assert p_value > 0.05, "Data does not appear to be uniformly distributed (reject H0)."

    chi2_stat, p_value = chisquare(counts_y, expected_frequency)
    assert p_value > 0.05, "Data does not appear to be uniformly distributed (reject H0)."

    # Or alternatively perform it to make sure each coordinate gets hit with equal frequency
    chi2_stat, p_value = chisquare(counts_pair, expected_frequency_pair)
    assert p_value > 0.05, "Data does not appear to be uniformly distributed (reject H0)."

def check_local_random(values, mu, sigma, n_nodes, number_samples):
    received_freq = [0 for i in range(n_nodes)]
    for i in values:
        received_freq[i] += 1

    expected_freq = [0 for i in range(n_nodes)]
    # For each value within 3 standard deviations of the mean, compute expected frequency 
    # and add to the appropriate bucket (99.7% of values fall within 3sd)
    for i in range(mu-6*sigma, mu+6*sigma+1):
        lower = i - 0.5
        upper = i + 0.5
        prob_in_bin = norm.cdf(upper, mu, sigma) - norm.cdf(lower, mu, sigma)

        # Python mod always gives positive values unlike c! yay
        bin_value = i  % n_nodes;
        expected_freq[bin_value] += round(prob_in_bin * number_samples)

    adjust = number_samples - sum(expected_freq)
    expected_freq[mu] += adjust

    chi2_stat, p_value = chisquare(received_freq, expected_freq)
    assert p_value > 0.05, "Data does not appear to be uniformly distributed (reject H0)."

def test_local_random():
    gen = PatternGenerator(16, 16, 4, 4)
    for t in [(0,0,4,6), (0,0,2,4), (8,8,4,2), (15,15,4,6)]:
        values_x = []
        values_y = []
        x_in, y_in, x_sig, y_sig = t
        for i in range(100000):
            x, y = gen.local_random(x_in, y_in, x_sig, y_sig)
            assert x >= 0 and x < 16
            assert y >= 0 and y < 16

            values_x.append(x)
            values_y.append(y)

        check_local_random(values_x, x_in, x_sig, 16, 100000)
        check_local_random(values_y, y_in, y_sig, 16, 100000)

    return 0

def test_all_to_row(generator):
    tests = [(i,j,k) for i in range(4) for j in range(4) for k in range(4)]
    for i,t in enumerate(tests):
        x, y = generator.all_to_row(t[0], t[1], t[2])
        assert x == t[0] and y == t[2], f"failed test case {i}, got (x,y) = ({x},{y}), expected ({t[0]},{t[2]})"

def test_all_to_col(generator):
    tests = [(i,j,k) for i in range(4) for j in range(4) for k in range(4)]
    for i,t in enumerate(tests):
        x, y = generator.all_to_col(t[0], t[1], t[2])
        assert x == t[2] and y == t[1], f"failed test case {i}, got (x,y) = ({x},{y}), expected ({t[2]},{t[1]})"


def test_all_to_one(generator):
    for i in range(4):
        for j in range(4):
            x, y = generator.all_to_one(i, j, 2, 2)
            assert x == 2 and y == 2
            x, y = generator.all_to_one(i, j, 1, 1)
            assert x == 1 and y == 1
            x, y = generator.all_to_one(i, j, 1, 3)
            assert x == 1 and y == 3

def test_bit_rev(generator):
    tests = [(0b10,0b01,0b01,0b10), (0b11, 0b00, 0b11, 0b00), (0b01,0b10,0b10,0b01)]
    for i, t in enumerate(tests):
        x, y = generator.bit_rev(t[0], t[1])
        assert x == t[2] and y == t[3], f"failed test case {i}, got (x,y) = ({x},{y}), expected ({t[2]},{t[3]})"

def test_tornado(generator):
    tests = [(0,0,1,1), (3,3,0,0), (3,0,0,1), (1,2,2,3), (2,2,3,3), (1,3,2,0), (0,3,1,0)]
    for i, t in enumerate(tests):
        x, y = generator.tornado(t[0], t[1])
        assert x == t[2] and y == t[3], f"failed test case {i}, got (x,y) = ({x},{y}), expected ({t[2]},{t[3]})"

def test_transpose(generator):
    tests = [(0,3,3,0), (1,2,2,1), (0,2,2,0), (0,0,0,0), (2,1,1,2), (3,1,1,3)]
    for i, t in enumerate(tests):
        x, y = generator.transpose(t[0], t[1])
        assert x == t[2] and y == t[3], f"failed test case {i}, got (x,y) = ({x},{y}), expected ({t[2]},{t[3]})"
