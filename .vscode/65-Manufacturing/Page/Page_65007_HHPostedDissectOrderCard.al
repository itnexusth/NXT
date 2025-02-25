page 65007 "NXT_HHPostedDissectOrderCard"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "BWK HH Tran. Header Posted";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    RefreshOnActivate = true;
    Caption = 'Hanheld - Posted Dissect Order Card (Bigwork)';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("BWK No."; Rec."BWK No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("BWK Order No."; Rec."BWK Order No.")
                {
                    Caption = 'Document No.';
                    ApplicationArea = All;
                }
                field("BWK Status"; Rec."BWK Status")
                {
                    ApplicationArea = All;
                }
            }
            part(NXT_HHPostedDissectOrderLines; NXT_HHPostedDissectOrderLines)
            {
                ApplicationArea = all;
                SubPageView = sorting("BWK Document Type", "BWK Document No.", "BWK Line No.");
                SubPageLink = "BWK Document Type" = field("BWK Document Type"), "BWK Document No." = field("BWK No.");
                UpdatePropagation = Both;
                Editable = false;
                Caption = 'Lines';
            }
        }

    }
}