pageextension 60028 "NXT Item Ledger Entries" extends "Item Ledger Entries"
{
    layout
    {
        // Add changes to page layout here
        addafter(Description)
        {
            //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
            field("NXT Return Case"; Rec."NXT Return Case")
            {
                ApplicationArea = All;
            }
            //Customize BW.WW LEK Wannarat 19-12-2024 ASB2412-0015
        }
        addafter("Unit of Measure Code")
        {
            field("NXT Quantity KG"; Rec."NXT Quantity KG")
            {
                ApplicationArea = All;
            }
            field("NXT Base Unit of Measure"; Rec."NXT Base Unit of Measure")
            {
                ApplicationArea = All;
            }
        }
        addafter("Cost Amount (Actual) (ACY)")
        {
            field("BWK Gen. Bus. Posting Group"; Rec."BWK Gen. Bus. Posting Group")
            {
                ApplicationArea = All;
            }
        }
        addbefore("BWK Vendor/Customer Name")
        {
            field("NXT_Source No."; Rec."Source No.")
            {
                ApplicationArea = All;
            }
        }

    }

    actions
    {
        addafter("BWK Print Sticker")
        {
            action("NXT Print Sticker")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'NXT Print Sticker';
                Image = PrintReport;

                trigger OnAction()
                var
                    ItemLedger: Record "Item Ledger Entry";
                begin
                    ItemLedger.SetCurrentKey("Order Type", "Order No.", "Order Line No.");
                    CurrPage.SetSelectionFilter(ItemLedger);

                    if ItemLedger.FindFirst() then
                        REPORT.RunModal(REPORT::"NXT Print Sticker Item Ledger", true, true, ItemLedger);
                end;
            }
        }

        addafter("BWK Print Sticker_Promoted")
        {
            actionref("NXT Print Sticker_Promoted"; "NXT Print Sticker")
            { }
        }

        modify("BWK Print Sticker")
        {
            Visible = false;
        }
    }

    var
        myInt: Integer;
}