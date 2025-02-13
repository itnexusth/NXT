pageextension 60041 "NXT_Handheld Activities" extends "BWK Handheld Activities"
{
    layout
    {
        addafter("HH Split Lot")
        {
            // field("HH Dissect Order"; Rec."HH Dissect Order")
            // {
            //     ApplicationArea = Suite;
            //     DrillDownPageId = "NXT - HH Dissect Order List";
            // }
            // field("HH Assembly Order"; Rec."HH Assembly Order")
            // {
            //     ApplicationArea = Suite;
            //     DrillDownPageID = "NXT - HH Assembly Order List";
            // }
        }
    }

    actions
    {
        // Add changes to page actions here
    }

    var
        myInt: Integer;
}