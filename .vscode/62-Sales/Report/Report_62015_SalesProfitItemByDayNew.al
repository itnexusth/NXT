/// <summary>
/// Report BWK Sales Return Receipt (ID 50040).
/// </summary>
/// //Customize BW.WW LEK Wannarat 19-12-2024 
report 62015 "NXTSalesProfitItemByDay"
{
    Caption = 'Sales Profit Item By Day - NXT';
    RDLCLayout = '.\.vscode\62-Sales\ReportDesigner\Report_62015_SalesProfitItemByDay.rdl';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(SalesInvoiceLineReport; "Sales Invoice Line")
        {
            UseTemporary = true;
            column(Doc_Type; "Price description") { }
            column(Doc_No_; "Order No.") { }
            column(Posting_Date; "Posting Date") { }
            column(CustomerNo; "Sell-to Customer No.") { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(Type; Type) { }
            column(Item_No_; "No.") { }
            column(Line_No_; "Line No.") { }
            column(MonthName; "Description 2") { }
            column(DocumentType; "Description 2") { }
            column(Item_Des; ItemDes) { }
            column(SalesAmount; "Line Amount") { }
            column(ActualAmount; Amount) { }
            column(ProfitAmt; ProfitAmt) { }
            column(Quantity; Quantity) { }
            column(SalesPersonName; SalesPersonName) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(USERID; _USERID) { }
            column(Cust_Name; Cust.Name) { }
            column(Cust_SearchName; Cust."Search Name") { }
            column(ItemLedger_EntryNo; "Appl.-to Item Entry") { }
            column(Value_EntryNo; "Appl.-from Item Entry") { }

            trigger OnAfterGetRecord()
            var
                Items: Record Item;
                ItemNo: Code[20];
                PostingDate: Date;
                DocumentType: Text;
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

                Clear(ProfitAmt);
                ProfitAmt := SalesInvoiceLineReport."Line Amount" + SalesInvoiceLineReport.Amount;

                if not Cust.Get(SalesInvoiceLineReport."Sell-to Customer No.") then
                    Cust.Init();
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
                field(ItemFilter; ItemFilter)
                {
                    ApplicationArea = All;
                    Caption = 'Item Filter';
                    TableRelation = Item."No.";
                }
                // field(CustomerFilter; CustomerFilter)
                // {
                //     ApplicationArea = All;
                //     Caption = 'Customer No.';
                //     TableRelation = Customer."No.";
                // }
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
        ProfitAmt: Decimal;
        Saleperson: Record "Salesperson/Purchaser";
        ItemDes: Text;
        DateFilter: Date;
        StartDate: Date;
        EndDate: Date;
        SalesPersonName: Text;
        Cust: Record Customer;
        ValueEntry, ValueEntry2 : Record "Value Entry";
        CustomerFilter: Text;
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
        vlItems: Record Item;
        vlSalesInvoiceHeader: Record "Sales Invoice Header";
        vlSalesInvoiceLine: Record "Sales Invoice Line";
        vlQuantity: Decimal;
    begin
        SalesInvoiceHeader.Reset();
        SalesInvoiceHeader.SetRange("Posting Date", StartDate, EndDate);
        if SalesInvoiceHeader.FindFirst() then begin
            repeat
                ValueEntry.Reset();
                if ItemFilter <> '' then
                    ValueEntry.SetFilter("Item No.", ItemFilter); //1706
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
                ValueEntry.SetRange("Document No.", SalesInvoiceHeader."No.");
                if ValueEntry.FindFirst() then begin
                    repeat
                        CalculateTotals(SalesInvoiceHeader."No.", SalesInvoiceHeader."Prices Including VAT", Enum::"Sales Document Type"::Invoice);

                        Clear(SalesAmount);
                        Clear(ActualAmount);
                        Clear(vlQuantity);

                        if not vlItems.Get(ValueEntry."Item No.") then
                            vlItems.Init();

                        SalesAmount := ValueEntry."Sales Amount (Actual)";
                        ActualAmount := ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Non-Invtbl.)";
                        if ValueEntry.Adjustment = false then begin
                            if not (ValueEntry."Entry Type" in [ValueEntry."Entry Type"::Rounding]) then
                                vlQuantity := Abs(ValueEntry."Valued Quantity");

                            // ItemLedgeEntry.Reset();
                            // ItemLedgeEntry.SetRange("Entry No.", ValueEntry."Item Ledger Entry No.");
                            // if ItemLedgeEntry.FindFirst() then
                            //     if ItemLedgeEntry."Unit of Measure Code" <> vlItems."Base Unit of Measure" then
                            //         vlQuantity := Abs(ItemLedgeEntry."Invoiced Quantity" / ItemLedgeEntry."Qty. per Unit of Measure");
                        end;

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := ValueEntry."Item No.";
                        SalesInvoiceLineReport."Price description" := 'Invoice';
                        SalesInvoiceLineReport."Order No." := ValueEntry."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := ValueEntry."Source No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                        SalesInvoiceLineReport."Posting Date" := SalesInvoiceHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlItems.Description;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesInvoiceHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := vlQuantity;
                        SalesInvoiceLineReport."Line Amount" := SalesAmount;
                        SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Bill-to Customer No." := ValueEntry."Salespers./Purch. Code";
                        SalesInvoiceLineReport."Appl.-from Item Entry" := ValueEntry."Entry No.";
                        SalesInvoiceLineReport."Appl.-to Item Entry" := ValueEntry."Item Ledger Entry No.";
                        SalesInvoiceLineReport.Insert(true);
                    until ValueEntry.Next = 0;
                end;
            until SalesInvoiceHeader.Next() = 0;
        end;

        //Insert Invoice type GL
        vlSalesInvoiceHeader.Reset();
        vlSalesInvoiceHeader.SetRange("Posting Date", StartDate, EndDate);
        if vlSalesInvoiceHeader.FindFirst() then begin
            repeat
                vlSalesInvoiceLine.Reset();
                vlSalesInvoiceLine.SetRange("Posting Date", StartDate, EndDate);
                vlSalesInvoiceLine.SetRange(Type, vlSalesInvoiceLine.Type::"G/L Account");
                vlSalesInvoiceLine.SetRange("Document No.", vlSalesInvoiceHeader."No.");
                if vlSalesInvoiceLine.FindFirst() then begin
                    repeat
                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        SalesAmount := vlSalesInvoiceLine."Line Amount";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := vlSalesInvoiceLine."No.";
                        SalesInvoiceLineReport."Price description" := 'Invoice';
                        SalesInvoiceLineReport."Order No." := vlSalesInvoiceLine."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesInvoiceLine."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesInvoiceLine."Posting Date";
                        SalesInvoiceLineReport.Description := SalesInvoiceLineReport.Description;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(vlSalesInvoiceHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := vlSalesInvoiceLine.Quantity;
                        SalesInvoiceLineReport."Line Amount" := SalesAmount;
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
        vlItems: Record Item;
        vlSalesCrMemoHeader: Record "Sales Cr.Memo Header";
        vlSalesCrMemoLine: Record "Sales Cr.Memo Line";
        vlQuantity: Decimal;
    begin
        SalesCrMemoHeader.Reset();
        SalesCrMemoHeader.SetRange("Posting Date", StartDate, EndDate);
        if SalesCrMemoHeader.FindFirst() then begin
            repeat
                ValueEntry.Reset();
                if ItemFilter <> '' then
                    ValueEntry.SetFilter("Item No.", ItemFilter); //1706
                ValueEntry.SetRange("Item Ledger Entry Type", ValueEntry."Item Ledger Entry Type"::Sale);
                ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Credit Memo");
                ValueEntry.SetRange("Document No.", SalesCrMemoHeader."No.");
                if ValueEntry.FindFirst() then begin
                    repeat
                        CalculateTotals(SalesCrMemoHeader."No.", SalesCrMemoHeader."Prices Including VAT", Enum::"Sales Document Type"::"Credit Memo");

                        Clear(SalesAmount);
                        Clear(ActualAmount);
                        Clear(vlQuantity);

                        if not vlItems.Get(ValueEntry."Item No.") then
                            vlItems.Init();

                        SalesAmount := Abs(ValueEntry."Sales Amount (Actual)");
                        ActualAmount := ValueEntry."Cost Amount (Actual)" + ValueEntry."Cost Amount (Non-Invtbl.)";
                        if ValueEntry.Adjustment = false then begin
                            if not (ValueEntry."Entry Type" in [ValueEntry."Entry Type"::Rounding]) then
                                vlQuantity := Abs(ValueEntry."Valued Quantity");
                        end;

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := ValueEntry."Item No.";
                        SalesInvoiceLineReport."Price description" := 'Credit Memo';
                        SalesInvoiceLineReport."Order No." := ValueEntry."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := ValueEntry."Source No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::" ";
                        SalesInvoiceLineReport."Posting Date" := SalesCrMemoHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlItems.Description;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesCrMemoHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := -vlQuantity;
                        SalesInvoiceLineReport."Line Amount" := -SalesAmount;
                        SalesInvoiceLineReport.Amount := ActualAmount;
                        SalesInvoiceLineReport."Bill-to Customer No." := ValueEntry."Salespers./Purch. Code";
                        SalesInvoiceLineReport."Appl.-from Item Entry" := ValueEntry."Entry No.";
                        SalesInvoiceLineReport."Appl.-to Item Entry" := ValueEntry."Item Ledger Entry No.";
                        SalesInvoiceLineReport.Insert(true);
                    until ValueEntry.Next = 0;
                end;
            until SalesCrMemoHeader.Next() = 0;
        end;

        //Insert Credit Memo type GL
        vlSalesCrMemoHeader.Reset();
        vlSalesCrMemoHeader.SetRange("Posting Date", StartDate, EndDate);
        if vlSalesCrMemoHeader.FindFirst() then begin
            repeat
                vlSalesCrMemoLine.Reset();
                vlSalesCrMemoLine.SetRange("Posting Date", StartDate, EndDate);
                vlSalesCrMemoLine.SetRange(Type, vlSalesCrMemoLine.Type::"G/L Account");
                vlSalesCrMemoLine.SetRange("Document No.", vlSalesCrMemoHeader."No.");
                if vlSalesCrMemoLine.FindFirst() then begin
                    repeat
                        Clear(SalesAmount);
                        Clear(ActualAmount);

                        SalesAmount := vlSalesCrMemoLine."Line Amount";

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := vlSalesCrMemoLine."No.";
                        SalesInvoiceLineReport."Price description" := 'Credit Memo';
                        SalesInvoiceLineReport."Order No." := vlSalesCrMemoLine."Document No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := vlSalesCrMemoLine."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport.Type := SalesInvoiceLineReport.Type::"G/L Account";
                        SalesInvoiceLineReport."Posting Date" := vlSalesCrMemoLine."Posting Date";
                        SalesInvoiceLineReport.Description := SalesInvoiceLineReport.Description;
                        SalesInvoiceLineReport."Description 2" := GetMonthText(Date2DMY(SalesCrMemoHeader."Posting Date", 2));
                        SalesInvoiceLineReport.Quantity := -vlSalesCrMemoLine.Quantity;
                        SalesInvoiceLineReport."Line Amount" := -SalesAmount;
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
        vlItem: Record Item;
        vlChargItem: Record "Item Charge";
        vlGLAcc: Record "G/L Account";
        vlDescription: Text;
    begin
        SalesHeader.Reset();
        SalesHeader.SetFilter("Document Type", '%1|%2', SalesHeader."Document Type"::Invoice, SalesHeader."Document Type"::"Credit Memo");
        SalesHeader.SetRange("Posting Date", StartDate, EndDate);
        SalesHeader.SetRange(Status, SalesHeader.Status::Released);
        if SalesHeader.FindFirst() then begin
            repeat
                Salesline.Reset();
                Salesline.SetRange("Document Type", SalesHeader."Document Type");
                Salesline.SetRange("Document No.", SalesHeader."No.");
                Salesline.SetFilter(Type, '%1|%2|%3', Salesline.Type::Item, Salesline.Type::"Charge (Item)", Salesline.Type::"G/L Account");
                if ItemFilter <> '' then
                    Salesline.SetRange("No.", ItemFilter);
                if Salesline.FindFirst() then begin
                    repeat
                        case Salesline.Type of
                            "Sales Line Type"::Item:
                                begin
                                    if not vlItem.Get(Salesline."No.") then
                                        vlItem.Init();
                                    vlDescription := vlItem.Description;
                                end;
                            "Sales Line Type"::"Charge (Item)":
                                begin
                                    if not vlChargItem.Get(Salesline."No.") then
                                        vlChargItem.Init();
                                    vlDescription := vlChargItem.Description;
                                end;
                            "Sales Line Type"::"G/L Account":
                                begin
                                    if not vlGLAcc.Get(Salesline."No.") then
                                        vlGLAcc.Init();
                                    vlDescription := vlGLAcc.Name;
                                end;
                        end;

                        SalesInvoiceLineReport.Init();
                        Line += 1;
                        SalesInvoiceLineReport."Document No." := Format(Line);
                        SalesInvoiceLineReport."No." := Salesline."No.";
                        SalesInvoiceLineReport."Price description" := 'BF-' + Format(SalesHeader."Document Type");
                        SalesInvoiceLineReport."Order No." := SalesHeader."No.";
                        SalesInvoiceLineReport."Sell-to Customer No." := Salesline."Sell-to Customer No.";
                        SalesInvoiceLineReport."Line No." := Line;
                        SalesInvoiceLineReport."Posting Date" := SalesHeader."Posting Date";
                        SalesInvoiceLineReport.Description := vlDescription;
                        SalesInvoiceLineReport."Description 2" := Format(Salesline.Type);
                        if SalesHeader."Document Type" = SalesHeader."Document Type"::Invoice then begin
                            SalesInvoiceLineReport.Quantity := Salesline.Quantity;
                            SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount";
                            SalesInvoiceLineReport.Amount := Round(SalesInvoiceLineReport.Quantity * Salesline."Unit Cost", 0.00001, '=') * -1;
                        end else if SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo" then begin
                            SalesInvoiceLineReport.Quantity := Salesline.Quantity * -1;
                            SalesInvoiceLineReport."Line Amount" := Salesline."Line Amount" * -1;
                            SalesInvoiceLineReport.Amount := Round(Salesline.Quantity * Salesline."Unit Cost", 0.00001, '=');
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