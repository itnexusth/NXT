// Customize...Edit By TP as 15-10-2024 ASB2410-0248
page 63001 "NXT Get Item Consignment Line"
{
    Permissions = tabledata 32 = RM;
    PageType = List;
    ApplicationArea = All;
    // UsageCategory = Administration;
    SourceTable = "Item Ledger Entry";
    Caption = 'Get Item Consignment Line';
    ModifyAllowed = true;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Entry Type"; Rec."Entry Type")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("NXT Sold Quantity"; Rec."NXT Sold Quantity")
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    var
                        ItemLedgerEntry: Record "Item Ledger Entry";
                        TotalQuantity: Integer;
                    begin
                        ItemLedgerEntry.Reset();
                        ItemLedgerEntry.SetFilter("Document No.", '%1', Rec."Document No.");
                        ItemLedgerEntry.SetFilter("Remaining Quantity", '<>%1', 0);
                        if ItemLedgerEntry.FindFirst() then begin
                            TotalQuantity := Rec."NXT Unsold Quantity" + Rec."NXT Sold Quantity";
                            if TotalQuantity > ItemLedgerEntry."Remaining Quantity" then begin
                                Error('Sold Quantity and Unsold Quantity are greater than Remaining Quantity in Document No. : %1', ItemLedgerEntry."Document No.");
                            end;
                        end;
                    end;
                }
                field("NXT Unsold Quantity"; Rec."NXT Unsold Quantity")
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    var
                        ItemLedgerEntry: Record "Item Ledger Entry";
                        TotalQuantity: Integer;
                    begin
                        ItemLedgerEntry.Reset();
                        ItemLedgerEntry.SetFilter("Document No.", '%1', Rec."Document No.");
                        ItemLedgerEntry.SetFilter("Remaining Quantity", '<>%1', 0);
                        if ItemLedgerEntry.FindFirst() then begin
                            TotalQuantity := Rec."NXT Unsold Quantity" + Rec."NXT Sold Quantity";
                            if TotalQuantity > ItemLedgerEntry."Remaining Quantity" then begin
                                Error('Sold Quantity and Unsold Quantity are greater than Remaining Quantity in Document No. : %1', ItemLedgerEntry."Document No.");
                            end;
                        end;
                    end;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Remaining Quantity"; Rec."Remaining Quantity")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                // Customize...Edit By TP as 25-10-2024 ASB2410-0446
                field("NXT Unit Price"; Rec."NXT Unit Price")
                {
                    ApplicationArea = All;
                    Editable = true;
                }

            }
        }
    }

    trigger OnAfterGetRecord()
    var
        lPriceListLine: Record "Price List Line";
        lPriceListHeader: Record "Price List Header";
    begin
        // Customize...Edit By TP as 25-10-2024 ASB2410-0446
        Clear(Rec."NXT Sold Quantity");
        Clear(Rec."NXT Unsold Quantity");
        // Find Sales Price By Customer
        lPriceListLine.Reset();
        lPriceListLine.SetFilter("Source Type", '%1', lPriceListLine."Source Type"::Customer);
        lPriceListLine.SetFilter("Source No.", '%1', Customer."No.");
        lPriceListLine.SetFilter("Product No.", '%1', Rec."Item No.");
        lPriceListLine.SetFilter(Status, '%1', lPriceListLine.Status::Active);
        // lPriceListLine.SetFilter("Price Includes VAT", '%1', Customer."Prices Including VAT");
        // lPriceListLine.SetFilter("VAT Bus. Posting Gr. (Price)", '%1', Customer."VAT Bus. Posting Group");
        if lPriceListLine.FindFirst() then begin
            Rec."NXT Unit Price" := lPriceListLine."Unit Price";
            Rec.Modify();
        end else begin
            // Find Sales Price By Customer Price Group
            lPriceListLine.Reset();
            lPriceListLine.SetFilter("Source Type", '%1', lPriceListLine."Source Type"::"Customer Price Group");
            lPriceListLine.SetFilter("Source No.", '%1', Customer."Customer Price Group");
            lPriceListLine.SetFilter("Product No.", '%1', Rec."Item No.");
            lPriceListLine.SetFilter(Status, '%1', lPriceListLine.Status::Active);
            // lPriceListLine.SetFilter("Price Includes VAT", '%1', Customer."Prices Including VAT");
            // lPriceListLine.SetFilter("VAT Bus. Posting Gr. (Price)", '%1', Customer."VAT Bus. Posting Group");
            if lPriceListLine.FindFirst() then begin
                Rec."NXT Unit Price" := lPriceListLine."Unit Price";
                Rec.Modify();
            end else begin
                // Find Sales Proce All Customer
                lPriceListLine.Reset();
                lPriceListLine.SetFilter("Source Type", '%1', lPriceListLine."Source Type"::"All Customers");
                lPriceListLine.SetFilter("Product No.", '%1', Rec."Item No.");
                lPriceListLine.SetFilter(Status, ' %1', lPriceListLine.Status::Active);
                // lPriceListLine.SetFilter("VAT Bus. Posting Gr. (Price)", '%1', Customer."VAT Bus. Posting Group");
                // lPriceListLine.SetFilter("Price Includes VAT", '%1', Customer."Prices Including VAT");
                if lPriceListLine.FindFirst() then begin
                    Rec."NXT Unit Price" := lPriceListLine."Unit Price";
                    Rec.Modify();
                end;
            end;
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        myInt: Integer;
    begin
        if CloseAction in [Action::No, Action::LookupOK] then begin
            "NXT CreateSaleInvoiceLines";
        end;
    end;

    local procedure "NXT CreateSaleInvoiceLines"()
    var
        SalesLine: Record "Sales Line";
        depositEntry: Record "BWK Deposit Entry";
        SalesHeader: Record "Sales Header";
        ItemLedgerEntry: Record "Item Ledger Entry";
        CheckItemLedEntry: Record "Item Ledger Entry";
        TotalUnitPrice: Decimal;
    begin

        If Not SalesHeader.get(DocumentType, DocumentNo) then
            Clear(SalesHeader);

        // Inset Item ledger Entry to sales invoice line
        ItemLedgerEntry.Copy(rec);
        CurrPage.SETSELECTIONFILTER(ItemLedgerEntry);
        if ItemLedgerEntry.FindSet() then
            repeat
                // Insert Line sold Quantity
                if ItemLedgerEntry."NXT Sold Quantity" <> 0 then begin
                    SalesLine.INIT;
                    SalesLine."Document Type" := DocumentType;
                    SalesLine."Document No." := DocumentNo;
                    SalesLine."Line No." := "NXT GetLastLine"();
                    SalesLine.INSERT(TRUE);
                    SalesLine.Type := SalesLine.Type::Item;
                    SalesLine.VALIDATE("No.", ItemLedgerEntry."Item No.");
                    SalesLine.VALIDATE(Quantity, ItemLedgerEntry."NXT Sold Quantity");

                    // if Customer."Prices Including VAT" then begin
                    //     TotalUnitPrice := ItemLedgerEntry."NXT Unit Price" + Round(ItemLedgerEntry."NXT Unit Price" * 0.07, 0.01);
                    // end else begin
                    //     SalesLine.Validate("Unit Price", ItemLedgerEntry."NXT Unit Price");
                    // end;
                    SalesLine.Validate("Unit Price", ItemLedgerEntry."NXT Unit Price");

                    SalesLine."NXT Select to Report" := True;
                    SalesLine."NXT Transfer Order" := ItemLedgerEntry."Document No.";
                    SalesLine.MODIFY(TRUE);
                end;

                // Insert Line Unsold Quantity
                if ItemLedgerEntry."NXT Unsold Quantity" <> 0 then begin
                    SalesLine.INIT;
                    SalesLine."Document Type" := DocumentType;
                    SalesLine."Document No." := DocumentNo;
                    SalesLine."Line No." := "NXT GetLastLine"();
                    SalesLine.INSERT(TRUE);
                    SalesLine.Type := SalesLine.Type::Item;
                    SalesLine.VALIDATE("No.", ItemLedgerEntry."Item No.");
                    SalesLine.VALIDATE(Quantity, ItemLedgerEntry."NXT Unsold Quantity");
                    SalesLine.Validate("Unit Price", 0);
                    SalesLine."NXT Transfer Order" := ItemLedgerEntry."Document No.";
                    SalesLine.MODIFY(TRUE);
                end;
            until ItemLedgerEntry.next = 0;
    end;

    procedure "NXT SetDocument"(NewDocumentNo: Code[20]; NewDocumentType: Enum "Sales Document Type"; NewCustomerNo: Code[20])
    begin
        DocumentNo := NewDocumentNo;
        DocumentType := NewdocumentType;
        Customer.get(NewCustomerNo); // Get Customer
    end;

    procedure "NXT GetLastLine"(): Integer
    var
        SalesLine: Record "Sales Line";
    begin
        SalesLine.reset;
        SalesLine.SetCurrentKey("Document Type", "Document No.", "Line No.");
        SalesLine.SetRange("Document Type", DocumentType);
        SalesLine.SetRange("Document No.", DocumentNo);
        if SalesLine.FindLast() then
            exit(SalesLine."Line No." + 10000);
        exit(10000);
    end;

    var
        DocumentNo: Code[20];
        DocumentType: Enum "Sales Document Type";
        Customer: Record Customer;
}