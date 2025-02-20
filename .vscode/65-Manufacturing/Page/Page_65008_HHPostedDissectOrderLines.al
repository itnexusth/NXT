page 65008 "NXT_HHPostedDissectOrderLines"
{
    PageType = ListPart;
    SourceTable = "BWK HH Tran. Line Posted";
    Caption = 'Lines';
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("BWK Journal Type"; Rec."BWK Journal Type")
                {
                    ApplicationArea = All;
                }
                field("BWK Item No."; Rec."BWK Item No.")
                {
                    ApplicationArea = All;
                    Caption = 'No.';
                }
                field("BWK Item Name"; Rec."BWK Item Name")
                {
                    ApplicationArea = All;
                    Caption = 'Description';
                }
                field("BWK Unit"; Rec."BWK Unit")
                {
                    ApplicationArea = All;
                }
                field("BWK Location Code"; Rec."BWK Location Code")
                {
                    ApplicationArea = All;
                }
                field("BWK Bin Code"; Rec."BWK Bin Code")
                {
                    ApplicationArea = All;
                }
                field("BWK Quantity"; Rec."BWK Quantity")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("BWK Lot No."; Rec."BWK Lot No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Exp Date"; Rec."BWK Exp Date")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

}