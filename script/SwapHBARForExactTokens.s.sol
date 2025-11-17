// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";

interface IHBARSwap {
    function swapHBARForExactTokens(
        bytes calldata pathReversed,
        address recipient,
        uint256 deadline,
        uint256 amountOut,
        uint256 amountInMaximum
    ) external payable returns (uint256 amountIn);
}

contract SwapHBARForExactTokensScript is Script {
    function run() external {
        console2.log(">>> swapHBARForExactTokens script start");

        address proxy = vm.envAddress("PROXY");

        bytes memory pathReversed = vm.envBytes("PATH_REVERSED");

        address recipient = vm.envAddress("RECIPIENT");
        uint256 deadline = vm.envUint("DEADLINE");
        uint256 amountOut = vm.envUint("AMOUNT_OUT");
        uint256 amountInMaximum = vm.envUint("AMOUNT_IN_MAXIMUM");

        console2.log("Proxy:", proxy);
        console2.log("Recipient:", recipient);
        console2.log("Deadline:", deadline);
        console2.log("AmountOut (exact tokens out):", amountOut);
        console2.log("AmountInMaximum (max HBAR wei):", amountInMaximum);
        console2.log("PathReversed length:", pathReversed.length);

        vm.startBroadcast();

        console2.log(">>> Calling swapHBARForExactTokens");

        uint256 amountIn = IHBARSwap(proxy).swapHBARForExactTokens{
            value: amountInMaximum
        }(
            pathReversed,
            recipient,
            deadline,
            amountOut,
            amountInMaximum
        );

        console2.log(">>> Swap finished, amountIn actually spent:", amountIn);

        vm.stopBroadcast();
    }
}