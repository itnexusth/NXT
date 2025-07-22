/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62014 "NXTSalesProfitCustomerByDay"
{
    Caption = 'Sales Profit Customer By Day - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62014_SalesProfitCustByDay.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
        {
            UseTemporary = true;
            column(Doc_Type; "No.") { }
            column(Doc_No_; "Order No.") { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }
            column(Item_No_; "No.") { }
            column(Line_No_; "Line No.") { }
            column(DocumentType; "Description 2") { }
            column(Customer_No_; "Sell-to Customer No.") { }
            column(Item_Des; ItemDes) { }
            column(SalesAmount; "Line Amount") { }
            column(ActualAmount; Amount) { }
            column(ProfitAmt; "Amount Including VAT") { }
            column(Posting_Date; "Posting Date") { }
            column(SalesPersonName; SalesPersonName) { }
            column(Cust_Name; Customers.Name) { }
            column(Quantity; Quantity) { }
            column(Cust_SearchName; Customers."Search Name") { }

            trigger OnAfterGetRecord()
            var
                Items: Record Item;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

                if not Items.Get("No.") then
                    Items.Init();

                ItemDes := Items.Description;

                Clear(SalesPersonName);
                Saleperson.Reset();
                Saleperson.SetRange(Code, SalesInvoiceLineReport."Bill-to Customer No.");
                if Saleperson.FindFirst() then
                    SalesPersonName := Saleperson.Name;

                // if (SalesInvoiceLineReport."Line Amount" = 0) and (SalesInvoiceLineReport.Amount = 0) then
                //     CurrReport.Skip();

                if not Customers.Get(SalesInvoiceLineReport."Sell-to Customer No.") then
                    Customers.Init();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(StartDate; StartDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date Start';
                }
                field(EndDate; EndDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date End';
                }
                // field(ItemFilter; ItemFilter)
                // {
                //     ApplicationArea = All;
                //     Caption = 'Item Filter';
                //     TableRelation = Item."No.";
                // }
                field(CustomerFilter; CustomerFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Customer No.';
                    TableRelation = Customer."No.";
                }
            }
        }
    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        if EndDate = 0D then
            EndDate := Today;
        ShowReportFilter := StrSubstNo('%1..%2', StartDate, EndDate);

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);
        SalesInvoiceLineReport.DeleteAll(true);

        InsertSalesInvoice();
        InsertSalesCreditMemo();
        InsertSalesInvCNBeforePost();

    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        _USERID: Text[50];
        ShowReportFilter: Text[200];
        ItemNo: Code[20];
        CustomerNo: Code[20];
        Month: Integer;
        MonthName: Text;
        SalesAmount: Decimal;
        ActualAmount: Decimal;
        Line: Integer;
        ItemFilter: Text;
        SalesHeader: Record "Sales Header";
        Salesline: Record "Sales Line";
        Saleperson: Record "Salesperson/Purchaser";
        ItemDes: Text;
        DateFilter: Date;
        StartDate: Date;
        EndDate: Date;
        SalesPersonName: Text;
        Cust: Record Customer;
        ValueEntry, ValueEntry2 : Record "Value Entry";
        CustomerFilter: Text;
        Customers: Record Customer;
        CustLedgEntry: Record "Cust. Ledger Entry";
        ItemLedgeEntry: Record "Item Ledger Entry";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        Currency: Record Currency;
        TotalAdjCostLCY: Decimal;
        VATAmount: Decimal;
        ProfitLCY: Decimal;
        ProfitPct: Decimal;
        AdjProfitLCY: Decimal;
        AdjProfitPct: Decimal;
        LineQty: Decimal;
        TotalNetWeight: Decimal;
        TotalGrossWeight: Decimal;
        TotalVolume: Decimal;
        TotalParcels: Decimal;
        CreditLimitLCYExpendedPct: Decimal;
        VATPercentage: Decimal;
        AmountInclVAT: Decimal;
        AmountLCY: Decimal;
        CostLCY: Decimal;
        CustAmount: Decimal;
        InvDiscAmount: Decimal;
        VATAmountText: Text[30];
        CurrExchRate: Record "Currency Exchange Rate";

    local procedure CalculateTotals(DocumentNo: Code[20]; PriceInclVat: Boolean; DocType: Enum "Sales Document Type")
    var
        CostCalcMgt: Codeunit "Cost Calculation Management";
        IsHandled: Boolean;
    begin
        CustAmount := 0;
        AmountInclVAT := 0;
        InvDiscAmount := 0;
        CostLCY := 0;
        LineQty := 0;
        TotalNetWeight := 0;
        TotalGrossWeight := 0;
        TotalParcels := 0;
        TotalAdjCostLCY := 0;

        case DocType of
            DocType::Invoice:
                begin
                    SalesInvoiceLine.SetRange("Document No.", DocumentNo);
                    if SalesInvoiceLine.Find('-') then
                        repeat
                            CustAmount += SalesInvoiceLine.Amount;
                            AmountInclVAT += SalesInvoiceLine."Amount Including VAT";
                            if PriceInclVat then
                                InvDiscAmount += SalesInvoiceLine."Inv. Discount Amount" / (1 + SalesInvoiceLine."VAT %" / 100)
                            else
                                InvDiscAmount += SalesInvoiceLine."Inv. Discount Amount";
                            CostLCY += SalesInvoiceLine.Quantity * SalesInvoiceLine."Unit Cost (LCY)";
                            LineQty += SalesInvoiceLine.Quantity;
                            TotalNetWeight += SalesInvoiceLine.Quantity * SalesInvoiceLine."Net Weight";
                            TotalGrossWeight += SalesInvoiceLine.Quantity * SalesInvoiceLine."Gross Weight";
                            if SalesInvoiceLine."Units per Parcel" > 0 then
                                TotalParcels += Round(SalesInvoiceLine.Quantity / SalesInvoiceLine."Units per Parcel", 1, '>');
                            if SalesInvoiceLine."VAT %" <> VATPercentage then
                                if VATPercentage = 0 then
                                    VATPercentage := SalesInvoiceLine."VAT %"
                                else
                                    VATPercentage := -1;
                            TotalAdjCostLCY += CostCalcMgt.CalcSalesInvLineCostLCY(SalesInvoiceLine) + CostCalcMgt.CalcSalesInvLineNonInvtblCostAmt(SalesInvoiceLine);
                        until SalesInvoiceLine.Next() = 0;
                end;

            DocType::"Credit Memo":
                begin
                    SalesCrMemoLine.SetRange("Document No.", DocumentNo);
                    if SalesCrMemoLine.Find('-') then
                        repeat
                            CustAmount += SalesCrMemoLine.Amount;
                            AmountInclVAT += SalesCrMemoLine."Amount Including VAT";
                            if PriceInclVat then
                                InvDiscAmount += SalesCrMemoLine."Inv. Discount Amount" / (1 + SalesCrMemoLine."VAT %" / 100)
                            else
                                InvDiscAmount += SalesCrMemoLine."Inv. Discount Amount";
                            CostLCY += SalesCrMemoLine.Quantity * SalesCrMemoLine."Unit Cost (LCY)";
                            LineQty += SalesCrMemoLine.Quantity;
                            TotalNetWeight += SalesCrMemoLine.Quantity * SalesCrMemoLine."Net Weight";
                            TotalGrossWeight += SalesCrMemoLine.Quantity * SalesCrMemoLine."Gross Weight";
                            TotalVolume += SalesCrMemoLine.Quantity * SalesCrMemoLine."Unit Volume";
                            if SalesCrMemoLine."Units per Parcel" > 0 then
                                TotalParcels += Round(SalesCrMemoLine.Quantity / SalesCrMemoLine."Units per Parcel", 1, '>');
                            if SalesCrMemoLine."VAT %" <> VATpercentage then
                                if VATpercentage = 0 then
                                    VATpercentage := SalesCrMemoLine."VAT %"
                                else
                                    VATpercentage := -1;
                            TotalAdjCostLCY += CostCalcMgt.CalcSalesCrMemoLineCostLCY(SalesCrMemoLine) + CostCalcMgt.CalcSalesCrMemoLineNonInvtblCostAmt(SalesCrMemoLine);
                        until SalesCrMemoLine.Next() = 0;
                end;
        end;
    end;

    local procedure InsertSalesInvoice()
    var
        vlCustomer: Record Customer;
        vlSalesInvoiceHeader: Record "Sales Invoice Header";
        vlSalesInvoiceLine: Record "Sales Invoice Line";
        vlQuantity: Decimal;
    begin
        SalesInvoiceHeader.Reset();
        if CustomerFilter <> '' then
            SalesInvoiceHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        SalesInvoiceHeader.SetRange("Posting Date", StartDate, EndDate);
        if SalesInvoiceHeader.FindFirst() then begin
            repeat
                Currency.Initialize(SalesInvoiceHeader."Currency Code");

                CalculateTotals(SalesInvoiceHeader."No.", SalesInvoiceHeader."Prices Including VAT", Enum::"Sales Document Type"::Invoice);

                VATAmount := AmountInclVAT - CustAmount;
                InvDiscAmount := Round(InvDiscAmount, Currency."Amount Rounding Precision");

                if SalesInvoiceHeader."Currency Code" = '' then
                    AmountLCY := CustAmount
                else
                    AmountLCY := CurrExchRate.ExchangeAmtFCYToLCY(WorkDate(), SalesInvoiceHeader."Currency Code", CustAmount, SalesInvoiceHeader."Currency Factor");

                CustLedgEntry.SetCurrentKey("Document No.");
                CustLedgEntry.SetRange("Document No.", SalesInvoiceHeader."No.");
                CustLedgEntry.SetRange("Document Type", CustLedgEntry."Document Type"::Invoice);
                CustLedgEntry.SetRange("Customer No.", SalesInvoiceHeader."Bill-to Customer No.");
                if not CustLedgEntry.IsEmpty() then begin
                    CustLedgEntry.CalcSums("Sales (LCY)");
                    AmountLCY := CustLedgEntry."Sales (LCY)";
                end;

                ProfitLCY := AmountLCY - CostLCY;
                if AmountLCY <> 0 then
                    ProfitPct := Round(100 * ProfitLCY / AmountLCY, 0.1);

                AdjProfitLCY := AmountLCY - TotalAdjCostLCY;

                if AmountLCY <> 0 then
                    AdjProfitPct := Round(100 * AdjProfitLCY / AmountLCY, 0.1);

                if not vlCustomer.Get(SalesInvoiceHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                Clear(vlQuantity);
                ValueEntry.Reset();
                if CustomerFilter <> '' then
                    ValueEntry.SetFilter("Source No.", CustomerFilter); //1706
                ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Customer);
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
                ValueEntry.SetRange("Document No.", SalesInvoiceHeader."No.");
                ValueEntry.SetRange(Adjustment, false);
                ValueEntry.SetFilter("Entry Type", '<>%1', ValueEntry."Entry Type"::Rounding);
                if ValueEntry.FindFirst() then begin
                    repeat
                        vlQuantity += Abs(ValueEntry."Valued Quantity");
                    until ValueEntry.Next() = 0;
                end;

                SalesInvoiceLineReport.Init();
                Line += 1;
                SalesInvoiceLineReport."Document No." := Format(Line);
                SalesInvoiceLineReport."No." := 'Invoice';
                SalesInvoiceLineReport."Order No." := SalesInvoiceHeader."No.";
                SalesInvoiceLineReport."Sell-to Customer No." := SalesInvoiceHeader."Sell-to Customer No.";
                SalesInvoiceLineReport."Line No." := Line;
                SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                SalesInvoiceLineReport."Posting Date" := SalesInvoiceHeader."Posting Date";
                SalesInvoiceLineReport.Description := vlCustomer.Name;
                SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesInvoiceHeader."Posting Date", 2));
                SalesInvoiceLineReport.Quantity := vlQuantity;
                SalesInvoiceLineReport."Line Amount" := AmountLCY; //Sales (LCY)
                SalesInvoiceLineReport.Amount := -TotalAdjCostLCY; //Adjusted Cost (LCY)
                SalesInvoiceLineReport."Amount Including VAT" := AdjProfitLCY; //Adjusted Profit (LCY)
                SalesInvoiceLineReport."Bill-to Customer No." := SalesInvoiceHeader."Salesperson Code";
                SalesInvoiceLineReport.Insert(true);
            until SalesInvoiceHeader.Next = 0;
        end;

        //Insert Invoice type GL
        vlSalesInvoiceHeader.Reset();
        if CustomerFilter <> '' then
            vlSalesInvoiceHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        vlSalesInvoiceHeader.SetRange("Posting Date", StartDate, EndDate);
        if vlSalesInvoiceHeader.FindFirst() then begin
            repeat
                if not vlCustomer.Get(vlSalesInvoiceHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                vlSalesInvoiceLine.Reset();
                vlSalesInvoiceLine.SetRange("Posting Date", StartDate, EndDate);
                vlSalesInvoiceLine.SetRange(Type, vlSalesInvoiceLine.Type::"G/L Account");
                vlSalesInvoiceLine.SetRange("Document No.", vlSalesInvoiceHeader."No.");
                if vlSalesInvoiceLine.FindFirst() then begin
                    repeat
                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := 'Invoice';
                        SalesInvoiceLineReport."Order No." := vlSalesInvoiceHeader."No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesInvoiceHeader."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesInvoiceHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlCustomer.Name;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(vlSalesInvoiceHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := vlSalesInvoiceLine.Quantity;
                        // SalesInvoiceLineReport."Line Amount" := SalesAmount;
                        // SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Bill-to Customer No." := vlSalesInvoiceHeader."Salesperson Code";
                        SalesInvoiceLineReport.Insert(true);
                    until vlSalesInvoiceLine.Next() = 0;
                end;
            until vlSalesInvoiceHeader.Next() = 0;
        end;
    end;

    local procedure InsertSalesCreditMemo()
    var
        vlCustomer: Record Customer;
        vlSalesCrMemoHeader: Record "Sales Cr.Memo Header";
        vlSalesCrMemoLine: Record "Sales Cr.Memo Line";
        vlQuantity: Decimal;
    begin
        SalesCrMemoHeader.Reset();
        if CustomerFilter <> '' then
            SalesCrMemoHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        SalesCrMemoHeader.SetRange("Posting Date", StartDate, EndDate);
        if SalesCrMemoHeader.FindFirst() then begin
            repeat
                Currency.Initialize(SalesCrMemoHeader."Currency Code");

                CalculateTotals(SalesCrMemoHeader."No.", SalesCrMemoHeader."Prices Including VAT", Enum::"Sales Document Type"::"Credit Memo");

                VATAmount := AmountInclVAT - CustAmount;
                InvDiscAmount := Round(InvDiscAmount, Currency."Amount Rounding Precision");

                if SalesCrMemoHeader."Currency Code" = '' then
                    AmountLCY := CustAmount
                else
                    AmountLCY := CurrExchRate.ExchangeAmtFCYToLCY(WorkDate(), SalesCrMemoHeader."Currency Code", CustAmount, SalesCrMemoHeader."Currency Factor");

                ProfitLCY := AmountLCY - CostLCY;

                if AmountLCY <> 0 then
                    ProfitPct := Round(100 * ProfitLCY / AmountLCY, 0.1);

                AdjProfitLCY := AmountLCY - TotalAdjCostLCY;

                if AmountLCY <> 0 then
                    AdjProfitPct := Round(100 * AdjProfitLCY / AmountLCY, 0.1);

                if not vlCustomer.Get(SalesCrMemoHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                Clear(vlQuantity);
                ValueEntry.Reset();
                if CustomerFilter <> '' then
                    ValueEntry.SetFilter("Source No.", CustomerFilter); //1706
                ValueEntry.SetRange("Source Type", ValueEntry."Source Type"::Customer);
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Credit Memo");
                ValueEntry.SetRange("Document No.", SalesCrMemoHeader."No.");
                ValueEntry.SetRange(Adjustment, false);
                ValueEntry.SetFilter("Entry Type", '<>%1', ValueEntry."Entry Type"::Rounding);
                if ValueEntry.FindFirst() then begin
                    repeat
                        vlQuantity += Abs(ValueEntry."Valued Quantity");
                    until ValueEntry.Next() = 0;
                end;

                SalesInvoiceLineReport.Init();
                Line += 1;
                SalesInvoiceLineReport."Document No." := Format(Line);
                SalesInvoiceLineReport."No." := 'Credit Memo';
                SalesInvoiceLineReport."Order No." := SalesCrMemoHeader."No.";
                SalesInvoiceLineReport."Sell-to Customer No." := SalesCrMemoHeader."Sell-to Customer No.";
                SalesInvoiceLineReport."Line No." := Line;
                SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                SalesInvoiceLineReport."Posting Date" := SalesCrMemoHeader."Posting Date";
                SalesInvoiceLineReport.Description := vlCustomer.Name;
                SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesCrMemoHeader."Posting Date", 2));
                SalesInvoiceLineReport.Quantity := -vlQuantity;
                SalesInvoiceLineReport."Line Amount" := -AmountLCY; //Sales (LCY)
                SalesInvoiceLineReport.Amount := TotalAdjCostLCY; //Adjusted Cost (LCY)
                SalesInvoiceLineReport."Amount Including VAT" := -AdjProfitLCY; //Adjusted Profit (LCY)
                SalesInvoiceLineReport."Bill-to Customer No." := SalesCrMemoHeader."Salesperson Code";
                SalesInvoiceLineReport.Insert(true);
            until SalesCrMemoHeader.Next = 0;
        end;

        //Insert Credit Memo type GL
        vlSalesCrMemoHeader.Reset();
        if CustomerFilter <> '' then
            vlSalesCrMemoHeader.SetFilter("Sell-to Customer No.", CustomerFilter);
        vlSalesCrMemoHeader.SetRange("Posting Date", StartDate, EndDate);
        if vlSalesCrMemoHeader.FindFirst() then begin
            repeat
                if not vlCustomer.Get(vlSalesCrMemoHeader."Sell-to Customer No.") then
                    vlCustomer.Init();

                vlSalesCrMemoLine.Reset();
                vlSalesCrMemoLine.SetRange("Posting Date", StartDate, EndDate);
                vlSalesCrMemoLine.SetRange(Type, vlSalesCrMemoLine.Type::"G/L Account");
                vlSalesCrMemoLine.SetRange("Document No.", vlSalesCrMemoHeader."No.");
                if vlSalesCrMemoLine.FindFirst() then begin
                    repeat
                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := 'Credit Memo';
                        SalesInvoiceLineReport."Order No." := vlSalesCrMemoHeader."No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesCrMemoHeader."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesCrMemoHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlCustomer.Name;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(vlSalesCrMemoHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := -vlSalesCrMemoLine.Quantity;
                        // SalesInvoiceLineReport."Line Amount" := -SalesAmount;
                        // SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Bill-to Customer No." := vlSalesCrMemoHeader."Salesperson Code";
                        SalesInvoiceLineReport.Insert(true);
                    until vlSalesCrMemoLine.Next() = 0;
                end;
            until vlSalesCrMemoHeader.Next() = 0;
        end;
    end;

    procedure InsertSalesInvCNBeforePost()
    var
        vlCustomer: Record Customer;
    begin
        SalesHeader.Reset();
        SalesHeader.SetFilter("Document Type", '%1|%2', SalesHeader."Document Type"::Invoice, SalesHeader."Document Type"::"Credit Memo");
        SalesHeader.SetRange("Posting Date", StartDate, EndDate);
        SalesHeader.SetRange(Status, SalesHeader.Status::Released);
        if CustomerFilter <> '' then
            SalesHeader.SetRange("Sell-to Customer No.", CustomerFilter);
        if SalesHeader.FindFirst() then begin
            repeat
                Salesline.Reset();
                Salesline.SetRange("Document Type", SalesHeader."Document Type");
                Salesline.SetRange("Document No.", SalesHeader."No.");
                Salesline.SetFilter(Type, '%1|%2|%3', Salesline.Type::Item, Salesline.Type::"Charge (Item)", Salesline.Type::"G/L Account");
                if Salesline.FindFirst() then begin
                    repeat
                        if not vlCustomer.Get(SalesHeader."Sell-to Customer No.") then
                            vlCustomer.Init();

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := 'BF-' + Format(SalesHeader."Document Type");
                        SalesInvoiceLineReport."Order No." := SalesHeader."No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := SalesHeader."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlCustomer.Name;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesHeader."Posting Date", 2));
                        if SalesHeader."Document Type" = SalesHeader."Document Type"::Invoice then begin
                            SalesInvoiceLineReport.Quantity := Salesline.Quantity;
                            SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
                            SalesInvoiceLineReport.Amount := Round(Salesline.Quantity * Salesline."Unit Cost", 0.00001, '=') * -1;
                            SalesInvoiceLineReport."Amount Including VAT" := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;
                        end else if SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo" then begin
                            SalesInvoiceLineReport.Quantity := Salesline.Quantity * -1;
                            SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount" * -1;
                            SalesInvoiceLineReport.Amount := Round(Salesline.Quantity * Salesline."Unit Cost", 0.00001, '=');
                            SalesInvoiceLineReport."Amount Including VAT" := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;
                        end;
                        SalesInvoiceLineReport."Bill-to Customer No." := SalesHeader."Salesperson Code";
                        SalesInvoiceLineReport.Insert(true);
                    until Salesline.Next = 0;
                end;
            until SalesHeader.Next = 0;
        end;
    end;

    local procedure GetMonthText(MonthSeq: Integer): Text
    begin
        MonthName := '';
        case MonthSeq of
            1:
                begin
                    MonthName := 'Jan';
                end;
            2:
                begin
                    MonthName := 'Feb';
                end;
            3:
                begin
                    MonthName := 'Mar';
                end;
            4:
                begin
                    MonthName := 'Apr';
                end;
            5:
                begin
                    MonthName := 'May';
                end;
            6:
                begin
                    MonthName := 'Jun';
                end;
            7:
                begin
                    MonthName := 'Jul';
                end;
            8:
                begin
                    MonthName := 'Aug';
                end;
            9:
                begin
                    MonthName := 'Sep';
                end;
            10:
                begin
                    MonthName := 'Oct';
                end;
            11:
                begin
                    MonthName := 'Nov';
                end;
            12:
                begin
                    MonthName := 'Dec';
                end;
        end;
        exit(MonthName);
    end;
}