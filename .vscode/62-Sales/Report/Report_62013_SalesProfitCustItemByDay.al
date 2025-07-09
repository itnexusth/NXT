// /// <summary>
// /// Report BWK Sales Return Receipt (ID 50040).
// /// </summary>
// /// //Customize BW.WW LEK Wannarat 19-12-2024 
// report 62013 "NXTSalesProfitCust&ItemByDay"
// {
//     Caption = 'Sales Profit Cust & Item By Day - NXT';
//     RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62013_SalesProfitCustItemByDay.rdl';
//     UsageCategory = ReportsAndAnalysis;
//     ApplicationArea = All;
//     DefaultLayout = RDLC;

//     dataset
//     {
//         dataitem(SalesInvoiceLineReport; "NXT Sales Cost")
//         {
//             UseTemporary = true;
//             column(ComInfo_Text_1; ComInfo_Text[1]) { }
//             column(ShowReportFilter; ShowReportFilter) { }
//             column(USERID; _USERID) { }
//             column(ItemNo; "Item No.") { }
//             column(Line_No_; "Line No.") { }
//             column(CustomerNo; "Customer No.") { }
//             column(Item_Des; ItemDes) { }
//             column(SalesAmount; "Sales Amount") { }
//             column(ActualAmount; "Cost Amount") { }
//             column(Posting_Date; "Posting Date") { }
//             column(SalesPersonName; SalesPersonName) { }
//             column(Cust_Name; Cust.Name) { }
//             column(Quantity; Quantity) { }
//             column(Cust_SearchName; Cust."Search Name") { }

//             trigger OnAfterGetRecord()
//             var
//                 Items: Record Item;
//             begin
//                 FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

//                 if not Items.Get("Item No.") then
//                     Items.Init();

//                 ItemDes := Items.Description;

//                 Clear(SalesPersonName);
//                 Saleperson.Reset();
//                 Saleperson.SetRange(Code, SalesInvoiceLineReport."Sales Person Code");
//                 if Saleperson.FindFirst() then
//                     SalesPersonName := Saleperson.Name;

//                 // if (SalesInvoiceLineReport."Sales Amount" = 0) and (SalesInvoiceLineReport."Cost Amount" = 0) then
//                 //     CurrReport.Skip();

//                 if not Cust.Get(SalesInvoiceLineReport."Customer No.") then
//                     Cust.Init();
//             end;
//         }
//     }

//     requestpage
//     {
//         layout
//         {
//             area(Content)
//             {
//                 field(StartDate; StartDate)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Date Start';
//                 }
//                 field(EndDate; EndDate)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Date End';
//                 }
//                 field(ItemFilter; ItemFilter)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Item Filter';
//                     TableRelation = Item."No.";
//                 }
//                 field(CustomerFilter; CustomerFilter)
//                 {
//                     ApplicationArea = All;
//                     Caption = 'Customer No.';
//                     TableRelation = Customer."No.";
//                 }
//             }
//         }
//     }

//     trigger OnPreReport()
//     var
//         myInt: Integer;
//     begin
//         if EndDate = 0D then
//             EndDate := Today;
//         ShowReportFilter := StrSubstNo('%1..%2', StartDate, EndDate);

//         _USERID := UserId;
//         _USERID := FunctionCenterII."BWK GetName"(_USERID);
//         SalesInvoiceLineReport.DeleteAll(true);

//         ValueEntry.Reset();
//         ValueEntry.SetFilter("Item Ledger Entry Type", '%1', ValueEntry."Item Ledger Entry Type"::Sale);
//         ValueEntry.SetFilter("Expected Cost", '%1', false);
//         ValueEntry.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
//         ValueEntry.SetFilter("Document Type", '%1', ValueEntry."Document Type"::"Sales Invoice");
//         if ItemFilter <> '' then
//             ValueEntry.SetFilter("Item No.", ItemFilter);
//         if CustomerFilter <> '' then
//             ValueEntry.SetFilter("Source No.", CustomerFilter);

//         if ValueEntry.FindFirst() then begin
//             repeat
//                 Line += 1;
//                 SalesInvoiceLineReport.Init();
//                 SalesInvoiceLineReport."No." := Format(Line);
//                 SalesInvoiceLineReport."Item No." := ValueEntry."Item No.";
//                 SalesInvoiceLineReport."Line No." := Line;
//                 SalesInvoiceLineReport."Customer No." := ValueEntry."Source No.";
//                 SalesInvoiceLineReport."Posting Date" := ValueEntry."Posting Date";
//                 SalesInvoiceLineReport."Sales Amount" := ValueEntry."Sales Amount (Actual)";
//                 SalesInvoiceLineReport."Cost Amount" := ValueEntry."Cost Amount (Actual)";
//                 SalesInvoiceLineReport."Sales Person Code" := ValueEntry."Salespers./Purch. Code";
//                 if ValueEntry.Adjustment = false then
//                     SalesInvoiceLineReport.Quantity := ValueEntry."Valued Quantity"
//                 else
//                     SalesInvoiceLineReport.Quantity := 0;
//                 SalesInvoiceLineReport.Insert(true);
//             until ValueEntry.Next = 0;
//         end;
//         InsertSalesInvBeforePost();

//     end;

//     var
//         FunctionCenter: Codeunit "BWK Function Center";
//         FunctionCenterII: Codeunit "BWK Function Center II";
//         ComInfo_Text: Array[10] of Text[250];
//         _USERID: Text[50];
//         ShowReportFilter: Text[200];
//         ItemNo: Code[20];
//         CustomerNo: Code[20];
//         Month: Integer;
//         MonthName: Text;
//         SalesAmount: Decimal;
//         ActualAmount: Decimal;
//         Line: Integer;
//         ItemFilter: Text;
//         SalesHeader: Record "Sales Header";
//         Salesline: Record "Sales Line";
//         Saleperson: Record "Salesperson/Purchaser";
//         ItemDes: Text;
//         DateFilter: Date;
//         StartDate: Date;
//         EndDate: Date;
//         SalesPersonName: Text;
//         Cust: Record Customer;
//         ValueEntry, ValueEntry2 : Record "Value Entry";
//         CustomerFilter: Text;

//     procedure InsertSalesInvBeforePost()
//     begin
//         SalesHeader.Reset();
//         SalesHeader.SetFilter("Document Type", '%1', SalesHeader."Document Type"::Invoice);
//         SalesHeader.SetFilter("Posting Date", '%1..%2', StartDate, EndDate);
//         SalesHeader.SetFilter(Status, '%1', SalesHeader.Status::Released);
//         if CustomerFilter <> '' then
//             SalesHeader.SetFilter("Sell-to Customer No.", '%1', CustomerFilter);
//         if SalesHeader.FindFirst() then begin
//             repeat
//                 Salesline.Reset();
//                 Salesline.SetFilter("Document Type", '%1', SalesHeader."Document Type");
//                 Salesline.SetFilter("Document No.", '%1', SalesHeader."No.");
//                 Salesline.SetFilter(Type, '%1', Salesline.Type::Item);
//                 if ItemFilter <> '' then
//                     Salesline.SetFilter("No.", '%1', ItemFilter);
//                 if Salesline.FindFirst() then begin
//                     repeat
//                         Line += 1;
//                         SalesInvoiceLineReport.Init();
//                         SalesInvoiceLineReport."No." := Format(Line);
//                         SalesInvoiceLineReport."Item No." := Salesline."No.";
//                         SalesInvoiceLineReport."Line No." := Line;
//                         SalesInvoiceLineReport."Customer No." := Salesline."Sell-to Customer No.";
//                         SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
//                         SalesInvoiceLineReport.Quantity := Salesline.Quantity * -1;
//                         SalesInvoiceLineReport."Sales Amount" := Salesline."Line Amount";
//                         SalesInvoiceLineReport."Cost Amount" := Round(SalesInvoiceLineReport.Quantity * Salesline."Unit Cost", 0.00001, '=');
//                         // SalesInvoiceLineReport."Cost Amount" := Salesline."Unit Cost";
//                         SalesInvoiceLineReport."Sales Person Code" := SalesHeader."Salesperson Code";
//                         SalesInvoiceLineReport.Insert(true);
//                     until Salesline.Next = 0;
//                 end;
//             until SalesHeader.Next = 0;
//         end;
//     end;
// }