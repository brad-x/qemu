# QEMU for vmctl and the qemu-hvdbt packages

QEMU with the changes that [vmctl](https://git.brad-x.com/brad/vmctl), the MacPorts port and the Homebrew formula `qemu-hvdbt` use: the hand-off to the [HybridHypervisor](https://git.brad-x.com/brad/HybridHypervisor) x86 engine, 3D on macOS, and fixes. Many of the macOS changes come from [UTM's QEMU](https://github.com/utmapp/qemu); the commits say which.

- Each QEMU version has a branch, such as `hvdbt-11.2`, which starts at QEMU's tag. Every commit after it is one change.
- A release is a tag such as `v11.2.0-hvdbt.1`, with one patch file. The packages apply it to the official archive from qemu.org, because an archive made by git lacks parts that QEMU's own has.

## Making a release

    scripts/hvdbt-release.sh v11.2.0-hvdbt.2

makes the tag and the patch file, and checks that it applies to QEMU's archive. Then push the tag and attach the file to a release.

## A new QEMU version

    git fetch https://gitlab.com/qemu-project/qemu.git tag v11.3.0
    git switch -c hvdbt-11.3 hvdbt-11.2
    git rebase --onto v11.3.0 v11.2.0

Then drop what upstream has taken over. This file and the release script aren't in the patch.
