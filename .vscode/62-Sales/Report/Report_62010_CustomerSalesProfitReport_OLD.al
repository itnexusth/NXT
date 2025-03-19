// /// <summary>
// /// Report BWK Sales Return Receipt (ID 50040).
// /// </summary>
// /// //Customize BW.WW LEK Wannarat 19-12-2024 
// report 62010 "NXT Cust-Sales & Profit Report"
// {
//     RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62010_Customer-SalesProfitReport.rdl';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;

//     dataset
//     {
//         dataitem(Value_Entry; "Value Entry")
//         {
//             DataItemTableView = where("Item Ledger Entry Type" = filter('Sale'), "Expected Cost" = filter(false), "Source Type" = filter('Customer'));
//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(USERID; _USERID) { }


//             column(Source_No_; "Source No.") { }
//             column(Cust_Name; Cust.Name) { }
//             column(SalesAmount; "Sales Amount (Actual)") { }
//             column(ActualAmount; ActualAmount) { }
//             column(Month1; Month_Actual[1]) { }
//             column(Month2; Month_Actual[2]) { }
//             column(Month3; Month_Actual[3]) { }
//             column(Month4; Month_Actual[4]) { }
//             column(Month5; Month_Actual[5]) { }
//             column(Month6; Month_Actual[6]) { }
//             column(Month7; Month_Actual[7]) { }
//             column(Month8; Month_Actual[8]) { }
//             column(Month9; Month_Actual[9]) { }
//             column(Month10; Month_Actual[10]) { }
//             column(Month11; Month_Actual[11]) { }
//             column(Month12; Month_Actual[12]) { }
//             column(Month1_Sales; Month_Sales[1]) { }
//             column(Month2_Sale; Month_Sales[2]) { }
//             column(Month3_Sale; Month_Sales[3]) { }
//             column(Month4_Sale; Month_Sales[4]) { }
//             column(Month5_Sale; Month_Sales[5]) { }
//             column(Month6_Sale; Month_Sales[6]) { }
//             column(Month7_Sale; Month_Sales[7]) { }
//             column(Month8_Sale; Month_Sales[8]) { }
//             column(Month9_Sale; Month_Sales[9]) { }
//             column(Month10_Sale; Month_Sales[10]) { }
//             column(Month11_Sale; Month_Sales[11]) { }
//             column(Month12_Sale; Month_Sales[12]) { }

//             trigger OnAfterGetRecord()
//             var
//                 i: Integer;
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
//                 if not Cust.Get("Source No.") then
//                     Cust.Init();

//                 Clear(Month_Actual);
//                 Clear(Month_Sales);
//                 for i := 1 to 12 do begin
//                     StartDate := DMY2Date(1, i, YearFilter);
//                     EndDate := CalcDate('1M-1D', StartDate);
//                     ValueEnt.Reset();
//                     ValueEnt.SetRange("Source Type", ValueEnt."Source Type"::Customer);
//                     ValueEnt.SetRange("Source No.", Value_Entry."Source No.");
//                     ValueEnt.SetRange("Posting Date", StartDate, EndDate);
//                     ValueEnt.SetRange("Item Ledger Entry Type", ValueEnt."Item Ledger Entry Type"::Sale);
//                     ValueEnt.SetRange("Expected Cost", false);
//                     if ValueEnt.FindFirst() then begin
//                         ValueEnt.CalcSums("Sales Amount (Actual)", "Cost Amount (Actual)");
//                         Month := Date2DMY(ValueEnt."Posting Date", 2);
//                         case Month of
//                             1:
//                                 begin
//                                     Month_Actual[1] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[1] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             2:
//                                 begin
//                                     Month_Actual[2] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[2] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             3:
//                                 begin
//                                     Month_Actual[3] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[3] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             4:
//                                 begin
//                                     Month_Actual[4] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[4] := ValueEnt."Sales Amount (Actual)";

//                                 end;
//                             5:
//                                 begin
//                                     Month_Actual[5] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[5] := ValueEnt."Sales Amount (Actual)";

//                                 end;
//                             6:
//                                 begin
//                                     Month_Actual[6] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[6] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             7:
//                                 begin
//                                     Month_Actual[7] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[7] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             8:
//                                 begin
//                                     Month_Actual[8] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[8] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             9:
//                                 begin
//                                     Month_Actual[9] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[8] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             10:
//                                 begin
//                                     Month_Actual[10] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[10] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             11:
//                                 begin
//                                     Month_Actual[11] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[11] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                             12:
//                                 begin
//                                     Month_Actual[12] := ValueEnt."Sales Amount (Actual)" + ValueEnt."Cost Amount (Actual)";
//                                     Month_Sales[12] := ValueEnt."Sales Amount (Actual)";
//                                 end;
//                         end;
//                     end;
//                 end;
//             end;


//         }
//     }

//     requestpage
//     {
//         layout
//         {
//             area(Content)
//             {
//                 field(YearFilter; YearFilter)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Year Filter';
//                 }
//             }
//         }

//         trigger OnOpenPage()
//         begin
//             YearFilter := Date2DMY(Today, 3);
//         end;
//     }

//     trigger OnPreReport()
//     var
//         i: Integer;
//         DateFilter: Date;
//         Litem: Record Item;
//     begin
//         ShowReportFilter := Format(YearFilter);

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);
//     end;

//     var
//         FunctionCenter: Codeunit "BWK Function Center";
//         FunctionCenterII: Codeunit "BWK Function Center II";
//         ComInfo_Text: Array[10] of Text[250];
//         _USERID: Text[50];
//         ShowReportFilter: Text[200];
//         ItemNo: Code[20];
//         Month: Integer;
//         MonthName: Text;
//         SalesAmount: Decimal;
//         ActualAmount: Decimal;
//         FilterItem: Query "NXT Item Sales Report";
//         SalesInvoiceLine: Query "NXT Item Sales Report";
//         ItemLedgerEntry: Query "NXT Item Ledger Entry";
//         YearFilter, MonthStart, MonthEnd : Integer;
//         Line: Integer;
//         ValueEnt: Record "Value Entry";
//         Items: Record Item;
//         StartDate, EndDate : Date;
//         EntryNo: Integer;
//         Month_Sales: array[12] of Decimal;
//         Month_Actual: array[12] of Decimal;
//         Cust: Record Customer;


// }
// //Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297