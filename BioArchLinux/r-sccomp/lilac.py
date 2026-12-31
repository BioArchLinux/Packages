#!/usr/bin/env python3
from lilaclib import *

import os
import sys
sys.path.append(os.path.normpath(f'{__file__}/../../../lilac-extensions'))
from lilac_r_utils import r_pre_build

def pre_build():
    r_pre_build(_G,
                expect_systemrequirements = "CmdStan (https://mc-stan.org/users/interfaces/cmdstan), C++14",
                extra_r_depends_cb = lambda _: ["cmdstanr"],
               )

def post_build():
    git_pkgbuild_commit()
    update_aur_repo()
