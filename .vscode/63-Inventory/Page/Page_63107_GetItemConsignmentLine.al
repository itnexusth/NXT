// Customize...Edit By TP as 15-10-2024 ASB2410-0248
page 63107 "NXT Get Item Consignment Line"
{
    Permissions = tabledata 32 = RM;
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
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
                }
                field("NXT Unsold Quantity"; Rec."NXT Unsold Quantity")
                {
                    ApplicationArea = All;
                    Editable = true;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    Editable = false;
                }

            }
        }
    }

    var
        myInt: Integer;
}