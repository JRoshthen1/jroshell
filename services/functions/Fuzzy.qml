pragma Singleton
import Quickshell
import "fuzzysort.js" as FuzzySort
// from https://github.com/end-4/dots-hyprland GPL-3.0 license 

/**
 * Wrapper for FuzzySort to play nicely with Quickshell's imports
 */

Singleton {
    function go(...args) {
        return FuzzySort.go(...args)
    }

    function prepare(...args) {
        return FuzzySort.prepare(...args)
    }
}

