pageextension 60005 "NXT Sales Invoice Subform" extends "Sales Invoice Subform"
{
    layout
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        addbefore(Type)
        {
            field("NXT Select to Report"; Rec."NXT Select to Report")
            {
                ApplicationArea = All;
            }
        }

        // Customize...Edit By TP as 15-10-2024 ASB2410-0487
        addafter("No.")
        {
            field("NXT Transfer Order"; Rec."NXT Transfer Order")
            {
                ApplicationArea = All;
            }
        }

        modify(Quantity)
        {
            trigger OnAfterValidate()
            var
                ItemLedgerEntry: Record "Item Ledger Entry";
            begin
                ItemLedgerEntry.Reset();
                ItemLedgerEntry.SetFilter("Document No.", '%1', Rec."NXT Transfer Order");
            end;
        }

    }

    actions
    {
        // Customize...Edit By TP as 15-10-2024 ASB2410-0249
        addlast(processing)
        {
            action("Select All")
            {
                ApplicationArea = All;
                Caption = 'Select All';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Approval;

                trigger OnAction()
                var
                    txtGetFilter: Text;
                    lsalesLine: Record "Sales Line";
                begin
                    // Customize...Edit By TP as 24-10-2024 ASB2410-0450
                    if Not Confirm('Are you sure to Select All Line ?', false) then begin
                        exit;
                    end;

                    lsalesLine.Reset();
                    lsalesLine.SetFilter("Document No.", '%1', Rec."Document No.");
                    lsalesLine.SetFilter("Document Type", '%1', Rec."Document Type");
                    if lsalesLine.FindFirst() then begin
                        lsalesLine.ModifyAll("NXT Select to Report", true, false); // Customize...Edit By TP as 24-10-2024 ASB2410-0451
                    end;
                end;
            }

            action("Clear Selected All")
            {
                ApplicationArea = All;
                Caption = 'Clear Selected All';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = ClearLog;

                trigger OnAction()
                var
                    txtGetFilter: Text;
                    lsalesLine: Record "Sales Line";
                begin
                    // Customize...Edit By TP as 24-10-2024 ASB2410-0451
                    if Not Confirm('Are you sure to Clear Select All Line ?', false) then begin
                        exit;
                    end;

                    lsalesLine.Reset();
                    lsalesLine.SetFilter("Document No.", '%1', Rec."Document No.");
                    lsalesLine.SetFilter("Document Type", '%1', Rec."Document Type");
                    if lsalesLine.FindFirst() then begin
                        lsalesLine.ModifyAll("NXT Select to Report", false, false); // Customize...Edit By TP as 24-10-2024 ASB2410-0451
                    end;

                end;
            }
        }

        // Customize...Edit By TP as 25-10-2024 ASB2410-0400
        addafter(GetShipmentLines)
        {
            action("Get Item Consignment Line")
            {
                ApplicationArea = All;
                Caption = 'Get Item Consignment Line';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Shipment;

                trigger OnAction()
                var
                    lGetItemConsignment: Page "NXT Get Item Consignment Line";
                    lItemLedgerEntry: Record "Item Ledger Entry";
                    lSalesHeader: Record "Sales Header";
                    lLocation: Record Location;
                begin
                    lSalesHeader.get(Rec."Document Type", Rec."Document No.");
                    lSalesHeader.TestField("Location Code");

                    lLocation.get(lSalesHeader."Location Code");
                    lLocation.TestField("NXT Consignment");

                    lItemLedgerEntry.Reset();
                    lItemLedgerEntry.SetFilter("Location Code", '%1', lSalesHeader."Location Code");
                    lItemLedgerEntry.SetFilter("Remaining Quantity", '<>%1', 0);

                    lGetItemConsignment.LookupMode(true);
                    lGetItemConsignment.SetTableView(lItemLedgerEntry);
                    lGetItemConsignment."NXT SetDocument"(lSalesHeader."No.", lSalesHeader."Document Type", lSalesHeader."Sell-to Customer No.");
                    lGetItemConsignment.RunModal();
                end;
            }
        }
    }

    var
        myInt: Integer;

}