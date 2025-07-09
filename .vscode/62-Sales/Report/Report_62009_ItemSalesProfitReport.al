// /// <summary>
// /// Report BWK Sales Return Receipt (ID 50040).
// /// </summary>
// /// //Customize BW.WW LEK Wannarat 19-12-2024 
// report 62009 "NXT Item-Sales & Profit Report"
// {
//     Caption = 'Item-Sales & Profit report - NXT';
//     RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62009_Item-SalesProfitReport.rdl';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;

//     dataset
//     {
//         dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
//         {
//             UseTemporary = true;
//             column(ItemNo; "No.") { }
//             column(Line_No_; "Line No.") { }
//             column(MonthName; "Description 2") { }
//             column(Item_Des; Description) { }
//             column(SalesAmount; "Line Amount") { }
//             column(ActualAmount; Amount * -1) { }
//             column(ProfitAmt; ProfitAmt) { }
//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(USERID; _USERID) { }
//             column(Customers_SearchName; Customers."Search Name") { }
//             column(Appl__from_Item_Entry; "Appl.-from Item Entry") { }

//             trigger OnAfterGetRecord()
//             var
//                 myInt: Integer;
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

//                 Clear(ProfitAmt);
//                 ProfitAmt := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;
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
//                 field(ItemFilter; ItemFilter)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Item No.';
//                     TableRelation = Item."No.";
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
//         i: Integer;
//         DateFilter: Date;
//         lrecItems: Record Item;
//     begin
//         ShowReportFilter := Format(MonthStart) + '/' + Format(YearFilter) + '...' + Format(MonthEnd) + '/' + Format(YearFilter);

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);
//         SalesInvoiceLineReport.DeleteAll(true);

//         for i := MonthStart to MonthEnd do begin
//             DateFilter := DMY2Date(1, i, YearFilter);
//             ItemLedgeEntry.Reset();
//             if ItemFilter <> '' then
//                 ItemLedgeEntry.SetFilter("Item No.", ItemFilter); //1706
//             ItemLedgeEntry.SetRange("Posting Date", DateFilter, CalcDate('CM', DateFilter));
//             ItemLedgeEntry.SetRange("Completely Invoiced", true);
//             ItemLedgeEntry.SetFilter("Document Type", '%1|%2', ItemLedgeEntry."Document Type"::"Sales Shipment", ItemLedgeEntry."Document Type"::"Sales Return Receipt");
//             if ItemLedgeEntry.FindFirst() then begin
//                 repeat
//                     Month := i;
//                     case Month of
//                         1:
//                             begin
//                                 MonthName := 'Jan';
//                             end;
//                         2:
//                             begin
//                                 MonthName := 'Feb';
//                             end;
//                         3:
//                             begin
//                                 MonthName := 'Mar';
//                             end;
//                         4:
//                             begin
//                                 MonthName := 'Apr';
//                             end;
//                         5:
//                             begin
//                                 MonthName := 'May';
//                             end;
//                         6:
//                             begin
//                                 MonthName := 'Jun';
//                             end;
//                         7:
//                             begin
//                                 MonthName := 'Jul';
//                             end;
//                         8:
//                             begin
//                                 MonthName := 'Aug';
//                             end;
//                         9:
//                             begin
//                                 MonthName := 'Sep';
//                             end;
//                         10:
//                             begin
//                                 MonthName := 'Oct';
//                             end;
//                         11:
//                             begin
//                                 MonthName := 'Nov';
//                             end;
//                         12:
//                             begin
//                                 MonthName := 'Dec';
//                             end;
//                     end;

//                     Clear(SalesAmount);
//                     Clear(ActualAmount);
//                     if not lrecItems.Get(ItemLedgeEntry."Item No.") then
//                         lrecItems.Init();
//                     ItemLedgeEntry.CalcFields("Sales Amount (Actual)", "Cost Amount (Actual)");
//                     SalesAmount := ItemLedgeEntry."Sales Amount (Actual)";
//                     ActualAmount := ItemLedgeEntry."Cost Amount (Actual)";
//                     SalesInvoiceLineReport.Init();
//                     Line += 1;
//                     SalesInvoiceLineReport."Document No." := Format(Line);
//                     SalesInvoiceLineReport."No." := ItemLedgeEntry."Item No.";
//                     SalesInvoiceLineReport."Sell-to Customer No." := ItemLedgeEntry."Source No.";
//                     SalesInvoiceLineReport."Line No." := Line;
//                     SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
//                     SalesInvoiceLineReport."Posting Date" := ItemLedgeEntry."Posting Date";
//                     SalesInvoiceLineReport.Description := lrecItems.Description;
//                     SalesInvoiceLineReport."Description 2" := MonthName;
//                     SalesInvoiceLineReport."Line Amount" := SalesAmount;
//                     SalesInvoiceLineReport.Amount := ActualAmount;
//                     SalesInvoiceLineReport."Appl.-from Item Entry" := ItemLedgeEntry."Entry No.";
//                     SalesInvoiceLineReport.Insert(true);
//                 until ItemLedgeEntry.Next = 0;
//             end;
//         end;
//         // InsertSalesInvBeforePost();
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
//         ItemFilter: Text;
//         SalesHeader: Record "Sales Header";
//         Salesline: Record "Sales Line";
//         ProfitAmt: Decimal;
//         ValueEntry: Record "Value Entry";
//         Customers: Record Customer;
//         ItemLedgeEntry: Record "Item Ledger Entry";

//     procedure InsertSalesInvBeforePost()
//     var
//         i: integer;
//         DateFilter, x : Date;
//     begin
//         for i := MonthStart to MonthEnd do begin
//             DateFilter := DMY2Date(1, i, YearFilter);
//             x := CalcDate('CM', DateFilter);
//             Month := i;
//             case
//                 Month of
//                 1:
//                     begin
//                         MonthName := 'JAN';
//                     end;
//                 2:
//                     begin
//                         MonthName := 'Feb';

//                     end;
//                 3:
//                     begin
//                         MonthName := 'Mar';

//                     end;
//                 4:
//                     begin
//                         MonthName := 'Apr';

//                     end;
//                 5:
//                     begin
//                         MonthName := 'May';

//                     end;
//                 6:
//                     begin
//                         MonthName := 'Jun';

//                     end;
//                 7:
//                     begin
//                         MonthName := 'Jul';

//                     end;
//                 8:
//                     begin
//                         MonthName := 'Aug';

//                     end;
//                 9:
//                     begin
//                         MonthName := 'Sep';

//                     end;
//                 10:
//                     begin
//                         MonthName := 'Oct';

//                     end;
//                 11:
//                     begin
//                         MonthName := 'Nov';

//                     end;
//                 12:
//                     begin
//                         MonthName := 'Dec';
//                     end;
//             end;

//             SalesHeader.Reset();
//             SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Invoice);
//             SalesHeader.SetFilter("Posting Date", '%1..%2', DateFilter, CalcDate('CM', DateFilter));
//             SalesHeader.SetRange(Status, SalesHeader.Status::Released);
//             if SalesHeader.FindFirst() then begin
//                 repeat
//                     Salesline.Reset();
//                     Salesline.SetRange("Document Type", SalesHeader."Document Type");
//                     Salesline.SetRange("Document No.", SalesHeader."No.");
//                     Salesline.SetRange(Type, Salesline.Type::Item);
//                     // if ItemFilter <> '' then
//                     //     Salesline.SetRange("No.", ItemFilter);
//                     if Salesline.FindFirst() then begin
//                         repeat
//                             Line += 1;
//                             SalesInvoiceLineReport.Reset();
//                             SalesInvoiceLineReport.SetRange("No.", Salesline."No.");
//                             SalesInvoiceLineReport.SetRange("Description 2", MonthName);
//                             SalesInvoiceLineReport.SetFilter("Posting Date", '%1..%2', DateFilter, CalcDate('CM', DateFilter));
//                             if SalesInvoiceLineReport.FindFirst() then begin
//                                 SalesInvoiceLineReport."Line Amount" += Salesline."Line Amount";
//                                 SalesInvoiceLineReport.Amount += Salesline.Quantity * Salesline."Unit Cost";
//                                 SalesInvoiceLineReport.Modify(true);
//                             end
//                             else begin
//                                 SalesInvoiceLineReport.Init();
//                                 SalesInvoiceLineReport."Document No." := Format(Line);
//                                 SalesInvoiceLineReport."No." := Salesline."No.";
//                                 SalesInvoiceLineReport."Line No." := Line;
//                                 SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
//                                 SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
//                                 SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
//                                 SalesInvoiceLineReport.Amount := Salesline.Quantity * Salesline."Unit Cost";
//                                 SalesInvoiceLineReport.Description := Salesline.Description;
//                                 SalesInvoiceLineReport."Description 2" := MonthName;
//                                 SalesInvoiceLineReport.Insert(true);
//                             end;
//                         until Salesline.Next = 0;
//                     end;
//                 until SalesHeader.Next = 0;
//             end;


//         end;
//     end;
// }
// //Customize BW.WW LEK Wannarat 21-10-2024 ASB2410-0297