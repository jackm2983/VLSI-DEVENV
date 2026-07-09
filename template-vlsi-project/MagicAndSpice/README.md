# Magic and Xschem template

This folder holds the schematic, layout, and LVS starter files used for the Magic/Xschem workflow.

## Tools

- Xschem is used for schematic entry and netlisting.
- Magic is used for layout editing.
- netlist is used for generating netlists from Magic and Xschem files.
- LVS is used to compare the schematic and layout netlists.

## Common workflow

1. Create the schematic in Xschem.
2. Create the corresponding layout in Magic.
3. Use the netlist command to export the schematic and magic netlists.
4. Run LVS to compare the two netlists.

## Helpful Magic commands

```bash
get_cells name_of_design
box x_coord y_coord
paint li
undo
erase
save
ext2spice
# select a region and press x to view the hierarchy
```

## Example commands

```bash
netlist file1.sch
netlist file2.mag
LVS file1.spice file2.spice file1 file2
```

The included xschemrc is set up to work from the template directory inside the container workspace. If you copy this template into a new project directory, keep the xschemrc file there or update it to match the new location.

