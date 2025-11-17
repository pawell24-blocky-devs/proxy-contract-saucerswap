// SPDX-License-Identifier: MIT
pragma solidity ^0.8.12;

import {Script, console2} from "forge-std/Script.sol";
import {SwapRouterProxyHedera} from "../src/SwapRouterProxyHedera.sol";

contract DeployProxy is Script {
    function run() external {
        address ROUTER = vm.envAddress("ROUTER");
        address WHBAR  = vm.envAddress("WHBAR");
        uint256 pk     = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(pk);
        SwapRouterProxyHedera proxy = new SwapRouterProxyHedera(ROUTER, WHBAR);
        vm.stopBroadcast();

        console2.log("PROXY:", address(proxy));
        console2.log("OWNER:", proxy.owner());
    }
}