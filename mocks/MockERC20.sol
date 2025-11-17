// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
contract MockERC20 is ERC20 {
    uint8 private _d;
    constructor(string memory n,string memory s,uint8 d,uint256 supply) ERC20(n,s){_d=d; _mint(msg.sender,supply);}
    function decimals() public view override returns(uint8){return _d;}
}