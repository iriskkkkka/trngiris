def hex_to_binary_lines(input_file, output_file, bits_per_line=25):
    hex_data = ""

    # Read and keep only valid hex characters (0–9, A–F)
    with open(input_file, "r") as f:
        for line in f:
            clean = "".join(c for c in line.strip() if c in "0123456789abcdefABCDEF")
            hex_data += clean

    print(f"Raw collected hex: {hex_data[:100]}...")  # debug (first 100 chars)

    if not hex_data:
        raise ValueError("No hex data found in input file!")

    # Convert hex string -> binary string
    bin_data = bin(int(hex_data, 16))[2:].zfill(len(hex_data) * 4)

    line_count = 0
    with open(output_file, "w") as f:
        for i in range(0, len(bin_data), bits_per_line):
            line = bin_data[i:i+bits_per_line]
            f.write(line + "\n")
            line_count += 1

    print(f"Total lines written: {line_count}")


if __name__ == "__main__":
    hex_to_binary_lines("rng_output.txt", "random_bin.pi", bits_per_line=25)
