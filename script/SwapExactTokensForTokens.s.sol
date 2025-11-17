// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

import {Script, console2} from "forge-std/Script.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SwapRouterProxyHedera} from "../src/SwapRouterProxyHedera.sol";

contract SwapExactTokensForTokensScript is Script {
    function run() external {
        address payable PROXY = payable(vm.envAddress("PROXY"));
        address TOKEN_IN      = vm.envAddress("TOKEN_IN");
        address TOKEN_OUT     = vm.envAddress("TOKEN_OUT");
        uint256 FEE           = vm.envUint("FEE");
        uint256 AMOUNT_IN     = vm.envUint("AMOUNT_IN");
        uint256 MIN_OUT       = vm.envUint("MIN_AMOUNT_OUT");
        uint256 pk            = vm.envUint("PRIVATE_KEY");

        uint256 deadline = block.timestamp + 10 minutes;

        vm.startBroadcast(pk);

        console2.log("Approving proxy to spend TOKEN_IN...");
        bool ok = IERC20(TOKEN_IN).approve(PROXY, AMOUNT_IN);
        require(ok, "approve failed");

        bytes memory path = abi.encodePacked(
            TOKEN_IN,
            uint24(FEE),
            TOKEN_OUT
        );

        console2.log("Path length:", path.length);

        SwapRouterProxyHedera proxy = SwapRouterProxyHedera(PROXY);

        console2.log("Calling swapExactTokensForTokens...");
        uint256 amountOut = proxy.swapExactTokensForTokens(
            TOKEN_IN,
            AMOUNT_IN,
            path,
            msg.sender,
            deadline,
            MIN_OUT
        );

        console2.log("Swap done. amountOut =", amountOut);

        vm.stopBroadcast();
    }
}
