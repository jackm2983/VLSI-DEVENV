Must install Vivado 2025.2 into WSL and add to PATH. 

make update // if you are pulling from an existing repo (the whole vlsi project repo)
make sim // uses verilator or iverilor to simulate like ASIC folder, so you dont need vivado installed to see simulations of other people's rtl
// unless you are using ip, step 1 should be to simulate with verilator because it is fast and vscode based.
make vivado-gui // opens vivado 
make vivado-bitgen // generates the bit file
make push "message" // (pushes the whole vlsi project repo)
