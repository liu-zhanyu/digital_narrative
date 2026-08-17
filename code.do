*==============================================
* 读取数据（Excel格式）
*==============================================
cd D:\研究思路\政策叙事与数字政府\HSSC
import excel "data.xlsx", firstrow clear

*==============================================
* 设置面板结构
*==============================================
xtset id year

*==============================================
* 设置控制变量合集
*==============================================
global CON gover_size sci_tech info_infra popul_size econo_level indus_struc gover_effic digit_finan


*==============================================
* 表2：描述性统计
*==============================================
asdoc sum digit_trans digit_narra topic_cen gover_atten publi_atten gdpnear3_aver ///
    gover_size sci_tech info_infra popul_size econo_level indus_struc gover_effic digit_finan, ///
    save(描述性统计.doc) replace

*==============================================
* 附录：相关性分析
*==============================================
pwcorr digit_trans digit_narra topic_cen gover_atten publi_atten ///
    gover_size sci_tech info_infra popul_size econo_level indus_struc gover_effic digit_finan, sig


*==============================================
* 表3：基准回归
*==============================================
eststo clear

eststo model1: reghdfe digit_trans digit_narra, absorb(id year)
eststo model2: reghdfe digit_trans digit_narra $CON, absorb(id year)

esttab model1 model2 using "表3基准回归.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.1 ** 0.05 *** 0.01) ///
    title("基准回归") ///
    mtitles("未加入控制变量" "加入控制变量") ///
    keep(digit_narra $CON _cons) ///
    order(digit_narra $CON _cons) ///
    stats(N r2_a, fmt(%9.0f %9.3f) labels("观测值" "调整R²")) ///
    addnotes("注：括号内为标准误。" ///
             "因变量为digit_trans，自变量为digit_narra。" ///
             "两个模型均控制了年份固定效应和个体固定效应。" ///
             "*** p<0.01, ** p<0.05, * p<0.1") ///
    nogap ///
    replace


*==============================================
* 表6：工具变量结果（ivreghdfe，工具变量为 gdpnear3_aver）
*==============================================
eststo clear

* 不含控制变量
eststo model1: ivreghdfe digit_trans (digit_narra = gdpnear3_aver), first absorb(id year) cluster(id) savefirst savefprefix(first1_)
estadd scalar F1 = e(widstat)

* 含控制变量
eststo model2: ivreghdfe digit_trans (digit_narra = gdpnear3_aver) $CON, first absorb(id year) cluster(id) savefirst savefprefix(first2_)
estadd scalar F2 = e(widstat)

esttab first1_digit_narra model1 first2_digit_narra model2 using "表6工具变量结果.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.1 ** 0.05 *** 0.01) ///
    title("工具变量法（2SLS）估计结果") ///
    mtitles("第一阶段(未控制)" "第二阶段(未控制)" "第一阶段(控制)" "第二阶段(控制)") ///
    keep(digit_narra gdpnear3_aver $CON _cons) ///
    order(gdpnear3_aver digit_narra $CON _cons) ///
    stats(N r2_a widstat, fmt(%9.0f %9.3f %9.3f) labels("观测值" "调整R²" "第一阶段F值")) ///
    addnotes("注：括号内为标准误。" ///
             "因变量为digit_trans，内生自变量为digit_narra，工具变量为gdpnear3_aver。" ///
             "第一阶段回归的因变量为digit_narra，自变量为gdpnear3_aver。" ///
             "所有模型均控制了年份固定效应和个体固定效应。" ///
             "*** p<0.01, ** p<0.05, * p<0.1") ///
    nogap ///
    replace


*==============================================
* 表7：作用机制检验结果（政府关注度）
*==============================================
eststo clear

eststo model1: reghdfe gover_atten digit_narra, absorb(id year)
eststo model2: reghdfe gover_atten digit_narra $CON, absorb(id year)
eststo model3: reghdfe digit_trans digit_narra gover_atten, absorb(id year)
eststo model4: reghdfe digit_trans digit_narra gover_atten $CON, absorb(id year)

esttab model1 model2 model3 model4 using "表7作用机制检验_政府关注度.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.1 ** 0.05 *** 0.01) ///
    title("作用机制检验：政府关注度") ///
    mtitles("Gover(未控制)" "Gover(控制)" "Trans(未控制)" "Trans(控制)") ///
    keep(digit_narra gover_atten $CON _cons) ///
    order(digit_narra gover_atten $CON _cons) ///
    stats(N r2_a, fmt(%9.0f %9.3f) labels("观测值" "调整R²")) ///
    addnotes("注：括号内为标准误。" ///
             "模型1-2：被解释变量为政府关注度(gover_atten)。" ///
             "模型3-4：被解释变量为数字化转型(digit_trans)。" ///
             "两个模型均控制了年份固定效应和个体固定效应。" ///
             "*** p<0.01, ** p<0.05, * p<0.1") ///
    nogap ///
    replace


*==============================================
* 表8：作用机制检验结果（公众关注度）
*==============================================
eststo clear

eststo model1: reghdfe publi_atten digit_narra, absorb(id year)
eststo model2: reghdfe publi_atten digit_narra $CON, absorb(id year)
eststo model3: reghdfe digit_trans digit_narra publi_atten, absorb(id year)
eststo model4: reghdfe digit_trans digit_narra publi_atten $CON, absorb(id year)

esttab model1 model2 model3 model4 using "表8作用机制检验_公众关注度.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.1 ** 0.05 *** 0.01) ///
    title("作用机制检验：公众关注度") ///
    mtitles("Public(未控制)" "Public(控制)" "Trans(未控制)" "Trans(控制)") ///
    keep(digit_narra publi_atten $CON _cons) ///
    order(digit_narra publi_atten $CON _cons) ///
    stats(N r2_a, fmt(%9.0f %9.3f) labels("观测值" "调整R²")) ///
    addnotes("注：括号内为标准误。" ///
             "模型1-2：被解释变量为公众关注度(publi_atten)。" ///
             "模型3-4：被解释变量为数字化转型(digit_trans)。" ///
             "两个模型均控制了年份固定效应和个体固定效应。" ///
             "*** p<0.01, ** p<0.05, * p<0.1") ///
    nogap ///
    replace


*==============================================
* 表9：调节效应检验（叙事主题丰富度）
*==============================================
eststo clear

* 生成交互项所需的中心化变量

eststo model1: reghdfe digit_trans c.c_digit_narra#c.c_topic_cen digit_narra topic_cen, absorb(id year)
eststo model2: reghdfe digit_trans c.c_digit_narra#c.c_topic_cen digit_narra topic_cen $CON, absorb(id year)

esttab model1 model2 using "表9调节效应检验.rtf", ///
    b(%9.3f) se(%9.3f) star(* 0.1 ** 0.05 *** 0.01) ///
    title("调节效应检验：叙事主题丰富度") ///
    mtitles("未加入控制变量" "加入控制变量") ///
    keep(c.c_digit_narra#c.c_topic_cen digit_narra topic_cen $CON _cons) ///
    order(c.c_digit_narra#c.c_topic_cen digit_narra topic_cen $CON _cons) ///
    stats(N r2_a, fmt(%9.0f %9.3f) labels("观测值" "调整R²")) ///
    addnotes("注：括号内为标准误。" ///
             "因变量为digit_trans，自变量为digit_narra。" ///
             "调节变量为叙事主题丰富度(topic_cen)。" ///
             "两个模型均控制了年份固定效应和个体固定效应。" ///
             "*** p<0.01, ** p<0.05, * p<0.1") ///
    nogap ///
    replace