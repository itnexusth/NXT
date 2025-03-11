// /// <summary>
// /// Report BWK Sales Return Receipt (ID 50040).
// /// </summary>
// /// //Customize BW.WW LEK Wannarat 19-12-2024 
// report 62009 "NXT Item-Sales & Profit Report"
// {
//     RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62009_Item-SalesProfitReport.rdl';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;

//     dataset
//     {
//         dataitem(Integer; Integer)
//         {
//             DataItemTableView = sorting(Number) WHERE(Number = FILTER(1));

//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(USERID; _USERID) { }

//             dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
//             {
//                 UseTemporary = true;
//                 column(ItemNo; "Document No.") { }
//                 column(Line_No_; "Line No.") { }
//                 column(MonthName; "Description 2") { }
//                 column(Item_Des; Description) { }
//                 column(SalesAmount; "Line Amount") { }
//                 column(ActualAmount; Amount) { }
//             }

//             trigger OnAfterGetRecord()
//             var
//                 i: Integer;
//                 DateFilter: Date;
//                 Litem: Record Item;
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

//                 Clear(FilterItem);
//                 Clear(SalesInvoiceLine);
//                 Clear(ItemLedgerEntry);
//                 Line := 0;
//                 FilterItem.Open();
//                 WHILE FilterItem.READ DO BEGIN
//                     Litem.Reset();
//                     Litem.Get(FilterItem.No_);
//                     for i := MonthStart to MonthEnd do begin
//                         DateFilter := DMY2Date(1, i, YearFilter);
//                         Clear(SalesInvoiceLine);
//                         SalesInvoiceLine.SetFilter(ItemNo_Filter, '%1', FilterItem.No_);
//                         SalesInvoiceLine.SetFilter(Posting_Date_Filter, '%1..%2', DateFilter, CalcDate('CM', DateFilter));
//                         SalesInvoiceLine.Open();
//                         WHILE SalesInvoiceLine.READ DO BEGIN
//                             ItemNo := SalesInvoiceLine.No_;
//                             SalesAmount := SalesInvoiceLine.Line_Amount;

//                             Clear(ItemLedgerEntry);
//                             ItemLedgerEntry.SetFilter(ItemNo_Filter, '%1', FilterItem.No_);
//                             ItemLedgerEntry.SetFilter(Posting_Date_Filter, '%1..%2', DateFilter, CalcDate('CM', DateFilter));
//                             ItemLedgerEntry.Open();
//                             WHILE ItemLedgerEntry.READ DO BEGIN
//                                 ActualAmount := ItemLedgerEntry.Sales_Amount__Actual_;
//                             end;
//                             Month := i;
//                             case
//                                 Month of
//                                 1:
//                                     begin
//                                         MonthName := 'JAN';
//                                     end;
//                                 2:
//                                     begin
//                                         MonthName := 'Feb';

//                                     end;
//                                 3:
//                                     begin
//                                         MonthName := 'Mar';

//                                     end;
//                                 4:
//                                     begin
//                                         MonthName := 'Apr';

//                                     end;
//                                 5:
//                                     begin
//                                         MonthName := 'May';

//                                     end;
//                                 6:
//                                     begin
//                                         MonthName := 'Jun';

//                                     end;
//                                 7:
//                                     begin
//                                         MonthName := 'Jul';

//                                     end;
//                                 8:
//                                     begin
//                                         MonthName := 'Aug';

//                                     end;
//                                 9:
//                                     begin
//                                         MonthName := 'Sep';

//                                     end;
//                                 10:
//                                     begin
//                                         MonthName := 'Oct';

//                                     end;
//                                 11:
//                                     begin
//                                         MonthName := 'Nov';

//                                     end;
//                                 12:
//                                     begin
//                                         MonthName := 'Dec';

//                                     end;
//                             end;

//                             Line += 1;
//                             SalesInvoiceLineReport.Init();
//                             SalesInvoiceLineReport."Document No." := ItemNo;
//                             SalesInvoiceLineReport."Line No." := Month;
//                             SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
//                             SalesInvoiceLineReport.Description := Litem.Description;
//                             SalesInvoiceLineReport."Description 2" := MonthName;
//                             SalesInvoiceLineReport."Line Amount" := SalesAmount;
//                             SalesInvoiceLineReport.Amount := ActualAmount;
//                             SalesInvoiceLineReport.Insert(true);
//                         end;
//                     end;
//                 END;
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
//                 field(MonthStart; MonthStart)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Month Start';
//                 }
//                 field(MonthEnd; MonthEnd)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Month End';
//                 }
//             }
//         }

//         trigger OnOpenPage()
//         begin
//             YearFilter := Date2DMY(Today, 3);
//             MonthStart := 1;
//             MonthEnd := 12;
//         end;
//     }

//     trigger OnPreReport()
//     var
//         myInt: Integer;
//     begin
//         ShowReportFilter := Format(MonthStart) + '/' + Format(YearFilter) + '...' + Format(MonthEnd) + '/' + Format(YearFilter);

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);
//         SalesInvoiceLineReport.DeleteAll(true);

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

// }
// //Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297