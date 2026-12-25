# 接口回归与独立验证

[方法、结论和限制](README.md) · [周期数据](pairs.csv) · [分组统计](summary.csv) · [选型损失](ranking.csv) · [请求轨迹分析](flows.csv)

legacy 是当前默认的出口逻辑，shared 在窄链路上让 AXI 与网络共用一个出口槽。396 位时两种模式相同。old 采用原始固件，fenced 采用相同的带屏障固件分别运行两端。各行仅在本行范围内对比。

|组别|出口|组数|目标阶段 MAPE|P95|最大误差|
|---|---|---:|---:|---:|---:|
|original_56|legacy|56|4.49%|11.23%|16.17%|
|original_56|shared|56|4.22%|10.06%|11.23%|
|holdout_8|legacy|8|1.49%|3.93%|3.93%|
|holdout_8|shared|8|1.77%|4.87%|4.87%|
|old_short_32|legacy|32|6.32%|12.49%|16.17%|
|old_short_32|shared|32|5.73%|10.98%|11.23%|
|fenced_short_32|legacy|32|4.18%|12.54%|13.28%|
|fenced_short_32|shared|32|3.81%|11.63%|12.54%|
|old_long_2|legacy|2|0.47%|0.92%|0.92%|
|old_long_2|shared|2|0.47%|0.92%|0.92%|
|fenced_long_2|legacy|2|1.88%|3.49%|3.49%|
|fenced_long_2|shared|2|1.88%|3.49%|3.49%|
|old_solo_24|legacy|24|5.95%|12.49%|16.17%|
|old_solo_24|shared|24|5.20%|6.61%|11.23%|
|old_02_vortex_vecadd|legacy|8|5.87%|16.17%|16.17%|
|old_02_vortex_vecadd|shared|8|4.38%|5.59%|5.59%|
|old_gemm|legacy|8|5.55%|11.23%|11.23%|
|old_gemm|shared|8|6.02%|11.23%|11.23%|
|old_gather|legacy|8|6.44%|12.49%|12.49%|
|old_gather|shared|8|5.20%|6.61%|6.61%|
|old_mixed|legacy|8|7.42%|10.98%|10.98%|
|old_mixed|shared|8|7.30%|10.98%|10.98%|
|fenced_solo_24|legacy|24|3.30%|9.56%|13.28%|
|fenced_solo_24|shared|24|2.41%|6.41%|9.56%|
|fenced_02_vortex_vecadd|legacy|8|2.94%|13.28%|13.28%|
|fenced_02_vortex_vecadd|shared|8|1.28%|2.75%|2.75%|
|fenced_gemm|legacy|8|1.60%|5.29%|5.29%|
|fenced_gemm|shared|8|1.60%|5.29%|5.29%|
|fenced_gather|legacy|8|5.34%|9.56%|9.56%|
|fenced_gather|shared|8|4.35%|9.56%|9.56%|
|fenced_mixed|legacy|8|6.83%|12.54%|12.54%|
|fenced_mixed|shared|8|8.01%|12.54%|12.54%|

## 非并发短内核的卸载窗口

窗口减设备计数后，比较 CModel 与 RTL 剩余时间的差值。这里取每组绝对差值的中位数。

- old_short_32 legacy，24 组，中位数 1336.5 周期
- old_short_32 shared，24 组，中位数 1355.5 周期
- fenced_short_32 legacy，24 组，中位数 196.5 周期
- fenced_short_32 shared，24 组，中位数 199.5 周期

## 同一固件下的架构选择

按当前点序打破并列。损失是选中配置的 RTL 周期相对本负载 RTL 最快点的增幅。

|组别|模式|第一名命中|最坏损失|前三复选最坏损失|
|---|---|---:|---:|---:|
|original_56|legacy|7/7|0.00%|0.00%|
|original_56|shared|7/7|0.00%|0.00%|
|holdout_8|legacy|1/2|2.18%|0.00%|
|holdout_8|shared|1/2|2.18%|0.00%|
|old_short_32|legacy|4/4|0.00%|0.00%|
|old_short_32|shared|4/4|0.00%|0.00%|
|fenced_short_32|legacy|4/4|0.00%|0.00%|
|fenced_short_32|shared|4/4|0.00%|0.00%|

## 新计时窗口与独立验证明细

正号表示 CModel 估计的周期更多。

|组别|负载|架构|RTL|默认|共用出口槽|默认误差|共用出口槽误差|
|---|---|---|---:|---:|---:|---:|---:|
|fenced|02_vortex_vecadd|base|28037|27686|27686|-1.25%|-1.25%|
|fenced|02_vortex_vecadd|xy2|28037|27686|27686|-1.25%|-1.25%|
|fenced|02_vortex_vecadd|yx8|28109|27686|27686|-1.50%|-1.50%|
|fenced|02_vortex_vecadd|proof|30760|30998|30998|+0.77%|+0.77%|
|fenced|02_vortex_vecadd|cpu128|28002|27788|27788|-0.76%|-0.76%|
|fenced|02_vortex_vecadd|gpu4|32677|32046|32046|-1.93%|-1.93%|
|fenced|02_vortex_vecadd|narrow|33429|28988|33436|-13.28%|+0.02%|
|fenced|02_vortex_vecadd|ddr250|24449|23776|23776|-2.75%|-2.75%|
|fenced|gemm|base|23084|22921|22921|-0.71%|-0.71%|
|fenced|gemm|xy2|23084|22921|22921|-0.71%|-0.71%|
|fenced|gemm|yx8|23084|22921|22921|-0.71%|-0.71%|
|fenced|gemm|proof|38455|37656|37656|-2.08%|-2.08%|
|fenced|gemm|cpu128|23234|23325|23325|+0.39%|+0.39%|
|fenced|gemm|gpu4|17159|16251|16251|-5.29%|-5.29%|
|fenced|gemm|narrow|23438|22972|22972|-1.99%|-1.99%|
|fenced|gemm|ddr250|21804|22015|22015|+0.97%|+0.97%|
|fenced|gather|base|29683|28864|28864|-2.76%|-2.76%|
|fenced|gather|xy2|29683|28864|28864|-2.76%|-2.76%|
|fenced|gather|yx8|30626|28864|28864|-5.75%|-5.75%|
|fenced|gather|proof|34836|34249|34249|-1.69%|-1.69%|
|fenced|gather|cpu128|30058|28132|28132|-6.41%|-6.41%|
|fenced|gather|gpu4|51004|55882|55882|+9.56%|+9.56%|
|fenced|gather|narrow|32017|29263|32220|-8.60%|+0.63%|
|fenced|gather|ddr250|23960|22714|22714|-5.20%|-5.20%|
|fenced|mixed|base|131693|116559|116559|-11.49%|-11.49%|
|fenced|mixed|xy2|131693|116559|116559|-11.49%|-11.49%|
|fenced|mixed|yx8|153753|153649|153649|-0.07%|-0.07%|
|fenced|mixed|proof|152863|151834|151834|-0.67%|-0.67%|
|fenced|mixed|cpu128|131498|116609|116609|-11.32%|-11.32%|
|fenced|mixed|gpu4|144218|137175|137175|-4.88%|-4.88%|
|fenced|mixed|narrow|134083|131194|118489|-2.15%|-11.63%|
|fenced|mixed|ddr250|114338|100002|100002|-12.54%|-12.54%|
|fenced|03_hetero_concurrent|base|331862|320276|320276|-3.49%|-3.49%|
|fenced|key8|base|246697|247341|247341|+0.26%|+0.26%|
|holdout|affine|base|6520|6399|6399|-1.86%|-1.86%|
|holdout|affine|gpu4|6958|6892|6892|-0.95%|-0.95%|
|holdout|affine|narrow|6681|6574|6569|-1.60%|-1.68%|
|holdout|affine|proof|8766|8776|8776|+0.11%|+0.11%|
|holdout|stride|base|38448|39958|39958|+3.93%|+3.93%|
|holdout|stride|gpu4|40817|40905|40905|+0.22%|+0.22%|
|holdout|stride|narrow|39032|40074|40932|+2.67%|+4.87%|
|holdout|stride|proof|39285|39503|39503|+0.55%|+0.55%|
