// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
contract MockWHBAR is ERC20 {
    constructor() ERC20("Wrapped HBAR","WHBAR") {}
    receive() external payable { _mint(msg.sender, msg.value); }
    function deposit() external payable { _mint(msg.sender, msg.value); }
    function withdraw(uint256 amount) external { _burn(msg.sender, amount); (bool ok,) = msg.sender.call{value: amount}(""); require(ok,"send failed"); }
}
