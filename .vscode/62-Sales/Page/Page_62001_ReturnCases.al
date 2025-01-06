//Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
page 62001 "NXT Return Cases"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "NXT Return Cases";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                //Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
                field("NXT Code"; Rec."NXT Code")
                {
                    ApplicationArea = all;
                }
                field("NXT Description"; Rec."NXT Description")
                {
                    ApplicationArea = all;
                }
                //Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
            }
        }
    }
}
//Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024