# True Random Number Generator (TRNG)

A hardware-based True Random Number Generator implementation for FPGA, tested and validated on the Gowin Tang Nano 9K board.

## Overview

This project implements a high-quality True Random Number Generator (TRNG) that produces cryptographically secure random numbers. The design generates 64 random bits per 100 clock cycles and has been validated using the NIST Statistical Test Suite, demonstrating excellent randomness quality.

## Architecture

### Hardware Components

- **TRNG Cell Module (VHDL)**: Single-cell random byte generator
  - Generates 8 random bits (1 byte) every 100 clock cycles
  - Base building block for the complete TRNG system

- **TRNG Module (SystemVerilog)**: Complete random number generator
  - Instantiates 8 TRNG cells in parallel
  - Outputs 64 random bits every 100 clock cycles
  - Provides high-throughput random number generation

- **Top Module (SystemVerilog)**: UART interface
  - Implements UART communication protocol
  - Transmits generated random numbers to PC
  - Handles data serialization and communication timing

### Software Components

- **Python Data Collection Script**
  - Receives random data via UART interface
  - Stores collected random numbers to file
  - Enables batch data collection for statistical analysis

## Hardware Requirements

- **FPGA Board**: Gowin Tang Nano 9K
- **Interface**: UART connection to PC

## Testing and Validation

The generated random numbers have been validated using the [NIST Statistical Test Suite](https://github.com/terrillmoore/NIST-Statistical-Test-Suite), which is the industry standard for evaluating random number generators.

### Test Results

The TRNG has passed all NIST statistical tests, demonstrating:
- High-quality randomness
- Uniform distribution
- No detectable patterns or correlations
- Suitability for cryptographic applications

Complete test results are included in this repository.


## Performance

- **Generation Rate**: 64 bits per 100 clock cycles
- **Throughput**: Depends on system clock frequency
- **Quality**: Passes all NIST statistical tests

## Applications

This TRNG is suitable for:
- Cryptographic key generation
- Secure random number generation
- Monte Carlo simulations
- Gaming and lottery systems
- Security protocols and authentication
- Any application requiring high-quality random numbers


## Acknowledgments

- NIST Statistical Test Suite for random number validation
- Gowin Semiconductor for Tang Nano 9K development board

## References

- [NIST Statistical Test Suite](https://github.com/terrillmoore/NIST-Statistical-Test-Suite)
- Gowin Tang Nano 9K Documentation

## Contact

For questions or contributions, please open an issue or submit a pull request.
