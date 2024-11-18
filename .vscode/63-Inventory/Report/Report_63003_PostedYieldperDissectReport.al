// //Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297
// report 63003 "NXT Posted Yield% Dissect"
// {
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;
//     RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63003_PostedYieldDissectReport.rdl';


//     dataset
//     {
//         dataitem("NXT Dissect Order Header"; "NXT Dissect Order Header")
//         {
//             column(No_OutHead; "No.") { }
//             column(Item_No_OutHead; "Item No.") { }
//             column(Description_OutHead; Description) { }
//             column(Sum_Output_Qty_OutHead; "Sum Output Qty.") { }
//             column(Posting_Date_OutHead; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(USERID; _USERID) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(Sum_Cost_per_Unit; ProductCostperUnit) { }

//             dataitem(LineOutPut; "Item Ledger Entry")
//             {
//                 DataItemTableView = sorting("Entry No.") where("Entry Type" = filter("Entry Type"::"Positive Adjmt."));
//                 DataItemLink = "Document No." = field("No.");

//                 column(Document_No_OutputLine; "Document No.") { }
//                 column(Item_No_QutputLine; "Item No.") { }
//                 column(Description_QutputLine; Description) { }
//                 column(Location_QutputLine; "Location Code") { }
//                 column(Quantity_QutputLine; Quantity) { }
//                 column(UOM_QutputLine; "Unit of Measure Code") { }
//                 column(Bin_QutputLine; "BWK Bin Code") { }
//                 column(NXT_Yield_QutputLine; "NXT Yield %") { }
//                 column(Unit_Cost_QutputLine; GDecUnitCost_Out) { }
//                 column(Amount_QutputLine; "Cost Amount (Actual)") { }
//                 column(fixcostfortiprooteperUnit_12; fixcostfortiprooteperUnit) { }
//                 column(FixCosttiprooteTotal_13; FixCosttiprooteTotal) { }
//                 column(CostforTongueBodyTotal_14; CostforTongueBodyTotal) { }
//                 column(CostforTongueBodyperUnit_15; CostforTongueBodyperUnit) { }

//                 dataitem(LineConsumption; "Item Ledger Entry")
//                 {
//                     DataItemTableView = sorting("Entry No.") where("Entry Type" = filter("Entry Type"::"Negative Adjmt."));
//                     DataItemLink = "Document No." = field("Document No."),
//                     "NXT Tab Document Line No." = field("NXT Tab Document Line No.");

//                     column(Document_No_ConsumpLine; "Document No.") { }
//                     column(Item_No_ConsumpLine; "Item No.") { }
//                     column(Description_ConsumpLine; Description) { }
//                     column(Location_ConsumpLine; "Location Code") { }
//                     column(Quantity_ConsumpLine; Quantity) { }
//                     column(UOM_ConsumpLine; "Unit of Measure Code") { }
//                     column(Bin_ConsumpLine; "BWK Bin Code") { }
//                     column(Unit_Cost_ConsumpLine; GDecUnitCost_Consump) { }
//                     column(Amount_ConsumpLine; "Cost Amount (Actual)") { }

//                     trigger OnAfterGetRecord()
//                     var
//                         myInt: Integer;
//                     begin
//                         LineConsumption.CalcFields("Cost Amount (Actual)");
//                         If LineOutPut.Quantity <> 0 then
//                             GDecUnitCost_Consump := Round(LineConsumption."Cost Amount (Actual)" / LineConsumption.Quantity, 0.01);
//                     end;
//                 }
//                 trigger OnAfterGetRecord()
//                 var
//                     LItem: Record Item;
//                 begin
//                     LineOutPut.CalcFields("Cost Amount (Actual)");

//                     If LineOutPut.Quantity <> 0 then
//                         GDecUnitCost_Out := Round(LineOutPut."Cost Amount (Actual)" / LineOutPut.Quantity, 0.01);

//                     LItem.Reset();
//                     LItem.SetFilter("No.", '%1', LineOutPut."Item No.");
//                     LItem.SetFilter("Costing Method", '%1', LItem."Costing Method"::Standard);
//                     if LItem.FindFirst() then begin
//                         fixcostfortiprooteperUnit := LItem."Standard Cost"; //12
//                         FixCosttiprooteTotal := LineOutPut."Cost Amount (Actual)"; //13
//                         CostforTongueBodyTotal := 0; //14
//                         CostforTongueBodyperUnit := 0; //15
//                     end else begin
//                         fixcostfortiprooteperUnit := 0;//12
//                         FixCosttiprooteTotal := 0;//13
//                         CostforTongueBodyTotal := LineOutPut."Cost Amount (Actual)"; //14
//                         CostforTongueBodyperUnit := GDecUnitCost_Out;//15
//                     end;
//                 end;
//             }


//             trigger OnAfterGetRecord()
//             var
//                 LDocNo: Text;
//                 countComment: Integer;
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

//                 if "NXT Dissect Order Header"."Sum Cost per Unit" = 0 then begin
//                     "NXT Dissect Order Header".CalcFields("Sum Cons. Amt.", "Sum Output Qty.");
//                     if "NXT Dissect Order Header"."Sum Output Qty." <> 0 then
//                         ProductCostperUnit := round("NXT Dissect Order Header"."Sum Cons. Amt." / "NXT Dissect Order Header"."Sum Output Qty.", 0.01);
//                 end else
//                     ProductCostperUnit := "NXT Dissect Order Header"."Sum Cost per Unit";
//             end;
//         }
//     }

//     trigger OnPreReport()
//     var
//         myInt: Integer;
//     begin
//         ShowReportFilter := "NXT Dissect Order Header".GETFILTERS;

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);

//     end;

//     var
//         FunctionCenter: Codeunit "BWK Function Center";
//         FunctionCenterII: Codeunit "BWK Function Center II";
//         ComInfo_Text: Array[10] of Text[250];
//         ShowReportFilter: Text[200];
//         _USERID: Text[50];
//         GDecUnitCost_Out: Decimal; //Unit Cost Item Ledger Entry
//         GDecUnitCost_Consump: Decimal; //Unit Cost Item Ledger Entry
//         ProductCostperUnit: Decimal; //11
//         fixcostfortiprooteperUnit: Decimal;//12
//         FixCosttiprooteTotal: Decimal;//13
//         CostforTongueBodyTotal: Decimal;//14
//         CostforTongueBodyperUnit: Decimal;//15
// }
// //Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297