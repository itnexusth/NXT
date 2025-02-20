page 65006 "NXT_HH PostedDissectOrderList"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "BWK HH Tran. Header Posted";
    Caption = 'Hanheld - Posted Dissect Order (Bigwork)';
    SourceTableView = where("BWK Document Type" = filter("Dissect Order"));
    DeleteAllowed = false;
    InsertAllowed = false;
    CardPageId = NXT_HHPostedDissectOrderCard;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("BWK No."; Rec."BWK No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Order No."; Rec."BWK Order No.")
                {
                    ApplicationArea = All;
                }
                field("BWK Status"; Rec."BWK Status")
                {
                    ApplicationArea = All;
                }
                field("BWK Create By"; Rec."BWK Create By")
                {
                    ApplicationArea = All;
                }
                field("BWK Create Datetime"; Rec."BWK Create Datetime")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}