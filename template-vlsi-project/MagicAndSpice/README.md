xschem
magic
LVS

Common commands in the magic terminal:
    get_cells "name of design"
    box xcoord ycoord
    paint li / paint mcon / paint metal1 / paint poly / paint ndiff. 
    select full area and press x to show hierachical view. 

do ```netlist file1.sch``` to generate the xschem netlist
then do ```netlist file2.mag``` to generate the magic netlist

then do ```LVS file1.spice file2.spice file1 file2``` to see the LVS results
