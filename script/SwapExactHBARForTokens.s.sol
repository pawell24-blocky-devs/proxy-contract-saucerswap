// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";

interface IRouter {
    function swapExactHBARForTokens(
        bytes calldata path,
        address recipient,
        uint256 deadline,
        uint256 minAmountOut
    ) external payable;
}

contract SwapExactHBARForTokensScript is Script {
    function run() external {
        console2.log("Swapping HBAR for tokens...");
        address proxy = vm.envAddress("PROXY");
        bytes memory swapPath = vm.envBytes("SWAP_PATH");
        address recipient = vm.envAddress("RECIPIENT");
        uint256 deadline = vm.envUint("DEADLINE");
        uint256 minAmountOut = vm.envUint("MIN_AMOUNT_OUT");
        uint256 amountInWei = vm.envUint("AMOUNT_IN_WEI");

        vm.startBroadcast(vm.envUint("PRIVATE_KEY"));

        IRouter(proxy).swapExactHBARForTokens{value: amountInWei}(
            swapPath,
            recipient,
            deadline,
            minAmountOut
        );
        console2.log("Swap done.");

        vm.stopBroadcast();
    }
}