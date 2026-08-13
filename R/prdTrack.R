#' 清空临时表
#'
#' @param dms_token 第二个参数
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' prdTrack_delete
prdTrack_delete <- function(dms_token) {

  sql = paste0(" truncate table rds_erp_byd_src_t_prd_track_list_input ")


  res = tsda::mysql_delete2(token = dms_token,sql_str = sql)

  return(res)

}


#' 更新list表和表头表体数据
#'
#' @param dms_token 第二个参数
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' prdTrack_insert
prdTrack_insert <- function(dms_token) {
  sql1 = paste0("
INSERT OVERWRITE table rds_erp_byd_src_t_prd_track_list_input
SELECT a.*
FROM rds_erp_byd_src_t_prd_track_list_input a
LEFT JOIN rds_erp_byd_src_t_prd_track_list b
  ON a.FBillNO = b.FBillNO
  and a.FBillType = b.FBillType
  and a.FPlanStartDate = b.FPlanStartDate
  and a.FPlanFinishDate = b.FPlanFinishDate
  and a.FStatus = b.FStatus
  and a.FSupplyOrgNumber = b.FSupplyOrgNumber
  and a.FSupplyOrgName = b.FSupplyOrgName
  and a.FProcessStatus = b.FProcessStatus
WHERE b.FBillNO IS NULL;
 ")

  tsda::mysql_update2(token = dms_token,sql_str =sql1 )

  sql2 = paste0("
insert into rds_erp_byd_src_t_prd_track_list
SELECT
ROW_NUMBER() OVER (ORDER BY FBillNO, FPostDate)
+ IFNULL((SELECT MAX(fid) FROM rds_erp_byd_src_t_prd_track_list), 0) AS FID,
FBillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus,
FSupplyOrgNumber, FSupplyOrgName, FProcessStatus, FPostDate,
FYearPeriod, FAccountNumber, FAccountName, FResourceNumber,
FResourceName, FServiceNumber, FServiceName, FCostCenterNumber,
FCostCenterName, FMaterialNumber, FMaterialName, FSubMaterialNumber,
FSubMaterialName, FSrcBillName, FSrcBillNo, FSrcEntrySeq, FCompanyAmount,
FEvaluateQty, FTranAmount, FTotalReceiveAmt, FTotalProduceQty, FTotalVarianceQty,
FWIPMaterialConsume, FWIPMaterialConsumeQty, FWIPResourceConsume, FWIPOverheadAbsorbed, FWIPManualAdjust
 from rds_erp_byd_src_t_prd_track_list_input
")
  tsda::mysql_update2(token = dms_token,sql_str =sql2)


  sql3 = paste0("
insert into rds_erp_byd_src_t_prd_track(fid, FBillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus, FSupplyOrgNumber,
FSupplyOrgName, FProcessStatus, FIsDo, FLogMessage, FUpdateTime, FNeedUpdate)
select
ROW_NUMBER() OVER (ORDER BY FBillNO)
+ IFNULL((SELECT MAX(fid) FROM rds_erp_byd_src_t_prd_track), 0) AS FID,
FBillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus, FSupplyOrgNumber, FSupplyOrgName,
FProcessStatus,
0 as FIsDo, '' as FLogMessage,now() as  FUpdateTime, 0 as FNeedUpdate
from rds_erp_byd_src_t_prd_track_list_input
group by FBillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus, FSupplyOrgNumber, FSupplyOrgName,
FProcessStatus
                ")
  tsda::mysql_update2(token = dms_token,sql_str =sql3)

  sql4 = paste0("
INSERT INTO rds_erp_byd_src_t_prd_trackentry
(fentryid, FBillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus,
FSupplyOrgNumber, FSupplyOrgName, FProcessStatus, FSEQ, FPostDate, FYearPeriod, FAccountNumber, FAccountName, FResourceNumber,
FResourceName, FServiceNumber, FServiceName, FCostCenterNumber, FCostCenterName, FMaterialNumber,
FMaterialName, FSubMaterialNumber, FSubMaterialName, FSrcEntrySeq, FCompanyAmount, FCompanyCurrency,
FEvaluateQty, FTranAmount, FTotalReceiveAmt, FTotalProduceQty, FTotalProduceUnit, FTotalVarianceQty,
FWIPMaterialConsume, FWIPMaterialConsumeQty, FWIPResourceConsume, FWIPOverheadAbsorbed,
FWIPManualAdjust, FSrcBillName, FSrcBillNo, FSrcSeq, FIsDo, FLogMessage, FUpdateTime, FNeedUpdate)
select
ROW_NUMBER() OVER (ORDER BY FBillNO, FPostDate)
+ IFNULL((SELECT MAX(fentryid) FROM rds_erp_byd_src_t_prd_trackentry), 0) AS fentryid,
FbillNo, FBillType, FPlanStartDate, FPlanFinishDate, FStatus,
FSupplyOrgNumber, FSupplyOrgName, FProcessStatus,0, FPostDate, FYearPeriod, FAccountNumber, FAccountName,
FResourceNumber, FResourceName, FServiceNumber, FServiceName, FCostCenterNumber,
FCostCenterName, FMaterialNumber, FMaterialName, FSubMaterialNumber, FSubMaterialName,
FSrcEntrySeq,
REPLACE(REPLACE(SUBSTRING_INDEX(FCompanyAmount, ' ', 1),'#',0), ',', ''),
SUBSTRING_INDEX(FCompanyAmount, ' ', -1),
FEvaluateQty, FTranAmount, FTotalReceiveAmt,
NULLIF(REPLACE(REPLACE(SUBSTRING_INDEX(FTotalProduceQty, ' ', 1), '#', 0), ',', ''), '') AS FTotalProduceQty,
SUBSTRING_INDEX(FTotalProduceQty, ' ', -1),
FTotalVarianceQty, FWIPMaterialConsume, FWIPMaterialConsumeQty, FWIPResourceConsume,
FWIPOverheadAbsorbed, FWIPManualAdjust,
FSrcBillName, FSrcBillNo,
CASE
        WHEN LOCATE('-', FSrcEntrySeq) > 0
        THEN SUBSTRING(FSrcEntrySeq, LOCATE('-', FSrcEntrySeq) + 1)
        ELSE NULL   -- 或保留原值 FSrcEntrySeq
    END , 0, '', now(), 0
 from rds_erp_byd_src_t_prd_track_list_input
                ")
  tsda::mysql_update2(token = dms_token,sql_str =sql4)

  sql5 = paste0("TRUNCATE TABLE rds_erp_byd_src_t_prd_track_list_input;")


  res = tsda::mysql_update2(token = dms_token,sql_str =sql5 )
  return(res)

}



#' 查询list表
#'
#' @param dms_token 第二个参数
#' @param FStartDate
#' @param FEndDate
#'
#' @return 两个数的和
#' @export
#'
#' @examples
#' prdTrack_select
prdTrack_select <- function(dms_token,FStartDate,FEndDate) {
  sql = paste0("

select
FBillNo	as	单据编号	,
FBillType	as	生产订单类型	,
FPlanStartDate	as	生产开始时间	,
FPlanFinishDate	as	生产结束时间	,
FStatus	as	状态	,
FSupplyOrgNumber	as	对应公司编码	,
FSupplyOrgName	as	对应公司名称	,
FProcessStatus	as	生产跟踪单状态	,
FPostDate	as	过账日期	,
FYearPeriod	as	'会计期间/会计年度'	,
FAccountNumber	as	总账科目编码	,
FAccountName	as	总账科目名称	,
FResourceNumber	as	对应资源编码	,
FResourceName	as	对应资源名称	,
FServiceNumber	as	对应服务编码	,
FServiceName	as	对应服务名称	,
FCostCenterNumber	as	对应成本中心编码	,
FCostCenterName	as	对应成本中心名称	,
FMaterialNumber	as	物料编码	,
FMaterialName	as	物料名称	,
FSubMaterialNumber	as	对应物料编码	,
FSubMaterialName	as	对应物料名称	,
FSrcBillName	as	原始单据类型	,
FSrcBillNo	as	原始单据编号	,
FSrcEntrySeq	as	原始单据项目	,
FCompanyAmount	as	公司货币金额	,
FEvaluateQty	as	评估数量	,
FTranAmount	as	交易货币金额	,
FTotalReceiveAmt	as	总收货价值	,
FTotalProduceQty	as	总生产数量	,
FTotalVarianceQty	as	总生产差异	,
FWIPMaterialConsume	as	在产品物料消耗	,
FWIPMaterialConsumeQty	as	在产品物料消耗数量	,
FWIPResourceConsume	as	在产品资源消耗	,
FWIPOverheadAbsorbed	as	在产品间接费用吸收	,
FWIPManualAdjust	as	在产品手动调整
from rds_erp_byd_src_t_prd_track_list

WHERE cast(FPostDate as date) >= '",FStartDate,"' AND cast(FPostDate as date)  <= '",FEndDate,"';


               ")


  res = tsda::mysql_select2(token = dms_token,sql =sql )
  return(res)

}
