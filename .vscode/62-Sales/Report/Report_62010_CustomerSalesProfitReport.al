// /// <summary>
// /// Report BWK Sales Return Receipt (ID 50040).
// /// </summary>
// /// //Customize BW.WW LEK Wannarat 19-12-2024 
// report 62010 "NXT Cust-Sales & Profit Report"
// {
//     Caption = 'Cust-Sales & Profit Report - NXT';
//     RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62010_Customer-SalesProfitReport.rdl';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;
//     dataset
//     {
//         dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
//         {
//             UseTemporary = true;
//             column(CustomerNo; "Sell-to Customer No.") { }
//             column(Line_No_; "Line No.") { }
//             column(MonthName; "Description 2") { }
//             column(Customer_Name; Description) { }
//             column(SalesAmount; "Line Amount") { }
//             column(ActualAmount; Amount * -1) { }
//             column(ProfitAmt; ProfitAmt) { }

//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(USERID; _USERID) { }
//             column(Customers_SearchName; Customers."Search Name") { }
//             column(Appl__to_Item_Entry; "Appl.-from Item Entry") { }

//             trigger OnAfterGetRecord()
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

//                 Clear(ProfitAmt);
//                 ProfitAmt := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;

//                 if not Customers.Get("Sell-to Customer No.") then
//                     Customers.Init();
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
//                 field(CustomerFilter; CustomerFilter)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Customer Filter';
//                     TableRelation = Customer."No.";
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
//         LCustomer: Record Customer;
//     begin
//         ShowReportFilter := Format(MonthStart) + '/' + Format(YearFilter) + '...' + Format(MonthEnd) + '/' + Format(YearFilter);

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);
//         SalesInvoiceLineReport.DeleteAll(true);

//         for i := MonthStart to MonthEnd do begin
//             DateFilter := DMY2Date(1, i, YearFilter);
//             ItemLedgeEntry.Reset();
//             if CustomerFilter <> '' then
//                 ItemLedgeEntry.SetFilter("Source No.", CustomerFilter); //1706
//             ItemLedgeEntry.SetRange("Source Type", ItemLedgeEntry."Source Type"::Customer);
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
//                     if not LCustomer.Get(ItemLedgeEntry."Source No.") then
//                         LCustomer.Init();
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
//                     SalesInvoiceLineReport.Description := LCustomer.Name;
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
//         CustomerNo: Code[20];
//         Month: Integer;
//         MonthName: Text;
//         SalesAmount: Decimal;
//         ActualAmount: Decimal;
//         FilterCustomer: Query "NXT Customer Sales Report";
//         SalesInvoiceLine: Query "NXT Customer Sales Report";
//         CustLedgerEntry: Query "NXT Cust Ledger Entry";
//         YearFilter, MonthStart, MonthEnd : Integer;
//         Line: Integer;
//         CustomerFilter: Text;
//         SalesHeader: Record "Sales Header";
//         Salesline: Record "Sales Line";
//         ProfitAmt: Decimal;
//         TotalGroupMonth: array[12] of Decimal;
//         ValueEntry: Record "Value Entry";
//         Customers: Record Customer;
//         ItemLedgeEntry: Record "Item Ledger Entry";

//     procedure InsertSalesInvBeforePost()
//     var
//         i: integer;
//         DateFilter, x : Date;
//         LCustomer: Record Customer;
//     begin
//         for i := MonthStart to MonthEnd do begin
//             DateFilter := DMY2Date(1, i, YearFilter);
//             x := CalcDate('CM', DateFilter);
//             Month := i;
//             case Month of
//                 1:
//                     begin
//                         MonthName := 'Jan';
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
//             if CustomerFilter <> '' then
//                 SalesHeader.SetRange("Sell-to Customer No.", CustomerFilter);
//             if SalesHeader.FindFirst() then begin
//                 repeat
//                     Salesline.Reset();
//                     Salesline.SetRange("Document Type", SalesHeader."Document Type");
//                     Salesline.SetRange("Document No.", SalesHeader."No.");
//                     Salesline.SetRange(Type, Salesline.Type::Item);
//                     if Salesline.FindFirst() then begin
//                         repeat
//                             Line += 1;
//                             SalesInvoiceLineReport.Reset();
//                             SalesInvoiceLineReport.SetRange("Sell-to Customer No.", Salesline."Sell-to Customer No.");
//                             SalesInvoiceLineReport.SetRange("Description 2", MonthName);
//                             SalesInvoiceLineReport.SetFilter("Posting Date", '%1..%2', DateFilter, CalcDate('CM', DateFilter));
//                             if SalesInvoiceLineReport.FindFirst() then begin
//                                 SalesInvoiceLineReport."Line Amount" += Salesline."Line Amount";
//                                 SalesInvoiceLineReport.Amount += Salesline.Quantity * Salesline."Unit Cost";
//                                 SalesInvoiceLineReport.Modify(true);
//                             end
//                             else begin
//                                 if not LCustomer.Get(Salesline."Sell-to Customer No.") then
//                                     LCustomer.Init();

//                                 SalesInvoiceLineReport.Init();
//                                 SalesInvoiceLineReport."Document No." := Format(Line);
//                                 SalesInvoiceLineReport."Line No." := Line;
//                                 SalesInvoiceLineReport."Sell-to Customer No." := Salesline."Sell-to Customer No.";
//                                 SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
//                                 SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
//                                 SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
//                                 SalesInvoiceLineReport.Amount := Salesline.Quantity * Salesline."Unit Cost";
//                                 SalesInvoiceLineReport.Description := LCustomer.Name;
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