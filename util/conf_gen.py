import argparse

def main():
	parser = argparse.ArgumentParser(description="Generate a VHDL configuration.")
	parser.add_argument("--cfg-name", default="cfg")
	parser.add_argument("--entity-name", required=True)
	parser.add_argument("--arch-name", required=True)
	parser.add_argument("--inst-name", required=True, nargs='+')
	parser.add_argument("--inst-entity-name", required=True)
	parser.add_argument("--inst-arch-name", required=True)
	args = parser.parse_args()

	print(f"configuration {args.cfg_name} of {args.entity_name} is")
	print(f"\tfor {args.arch_name}")
	for inst_name in args.inst_name:
		print(f"\t\tfor {inst_name} : {args.inst_entity_name}")
		print(f"\t\t\tuse entity work.{args.inst_entity_name}({args.inst_arch_name});")
		print(f"\t\tend for;")
	print(f"\tend for;")
	print(f"end configuration;")

if __name__ == "__main__":
	main()
