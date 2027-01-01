// SPDX-License-Identifier: GPL-2.0-only
/*
 * Original FORGE reference kernel module.
 * This is not an NVIDIA driver and does not contain NVIDIA source or binaries.
 */

#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/init.h>

static int __init forge_refmod_init(void)
{
	pr_info("forge_refmod: reference kernel module loaded\n");
	return 0;
}

static void __exit forge_refmod_exit(void)
{
	pr_info("forge_refmod: reference kernel module unloaded\n");
}

module_init(forge_refmod_init);
module_exit(forge_refmod_exit);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Christopher Jones");
MODULE_DESCRIPTION("FORGE original reference kernel module for packaging demonstration");
MODULE_VERSION("1.0.0");
