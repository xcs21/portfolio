# -*- coding: utf-8 -*-
"""AISSPSS.py — SPSS 扩展命令实现（在 SPSS Statistics 的 Python 3 环境中运行）。

Run(args) 是 IBM SPSS 扩展框架约定的入口；自然语言解析复用 aispss_core.py，
生成 SPSS 语法后调用 spss.Submit() 执行，结果像原生命令一样出现在输出查看器。
"""
import os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import spss
import spssaux
from extension import Template, Syntax, processcmd

import aispss_core


def Run(args):
    oobj = Syntax([
        Template("PROMPT", subc="", ktype="literal", var="prompt", islist=True),
        Template("MODE", subc="OPTIONS", ktype="str", var="mode", vallist=["both", "syntax"]),
    ])
    args = args[args.keys()[0]]
    processcmd(oobj, args, aispss_run)


def aispss_run(prompt, mode="both"):
    """prompt: 自然语言分析需求；mode: both=生成并运行，syntax=只显示语法。"""
    text = " ".join(prompt) if isinstance(prompt, (list, tuple)) else str(prompt)
    res = aispss_core.build_syntax(text)
    print("\nAISSPSS · 意图：%s" % res["intent"])
    print("分析目标：%s" % res["title"])
    print("提示：%s\n" % res["explain"])
    print("------------------------------------------------------------")
    print(res["syntax"])
    print("------------------------------------------------------------")
    if str(mode).lower() == "both":
        spss.Submit(res["syntax"])
    else:
        print("（MODE=SYNTAX：仅生成语法，未执行）")
