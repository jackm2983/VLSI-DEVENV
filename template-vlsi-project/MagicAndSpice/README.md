# Magic and Xschem template

This folder holds the schematic, layout, and LVS starter files used for the Magic/Xschem workflow.

## Tools

- Xschem is used for schematic entry and netlisting.
- Magic is used for layout editing.
- netlist is used for generating netlists from Magic and Xschem files.
- LVS is used to compare the schematic and layout netlists.

## Common workflow

1. Open the schematic in Xschem.
2. Use the netlist command to export the schematic netlist.
3. Open the corresponding layout in Magic and export the layout netlist.
4. Run LVS to compare the two netlists.

## Helpful Magic commands

```bash
get_cells "name of design"
box xcoord ycoord
paint li / paint mcon / paint metal1 / paint poly / paint ndiff
select a region and press x to view the hierarchy
```

## Example commands

```bash
netlist file1.sch
netlist file2.mag
LVS file1.spice file2.spice file1 file2
```

The included xschemrc is set up to work from the template directory inside the container workspace. If you copy this template into a new project directory, keep the xschemrc file there or update it to match the new location.

