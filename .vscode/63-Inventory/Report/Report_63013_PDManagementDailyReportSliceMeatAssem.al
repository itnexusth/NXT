//Customize BW.WW LEK Wannarat 21-10-2024 
report 63013 "NXT PD Management-Assembly"
{
    Caption = 'NXT Assembly-PD Management Daily Report_Slice Meat';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63013_AssemblyPDMantDailyReportSliceMeat.rdl';

    dataset
    {
        dataitem("Posted Assembly Header"; "Posted Assembly Header")
        {
            column(No_FG; "No.") { }
            column(Item_No_FG; "Item No.") { }
            column(Description_FG; Description) { }
            column(Posting_Date_FG; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year,4>')) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(NXT_Total_Material_Weight_Kg_; "NXT Total Material Weight(Kg)") { }
            column(NXT_Total_Material_Cost; "NXT Total Material Cost") { }
            column(CostXProducedWeight; "NXT Material Cost(B/kg)") { }

            dataitem("Posted Assembly Line"; "Posted Assembly Line")
            {
                DataItemTableView = where(Type = filter(item));
                DataItemLink = "Document No." = field("No.");

                column(Document_No_RM; "Document No.") { }
                column(Item_No_RM; "No.") { }
                column(Description_RM; Description) { }
                column(Quantity_RM; Abs(Quantity)) { }
                column(YieldItem_RM; YieldItem) { }
                column(SettingYield_RM; SettingYield) { }
                column(DiffYield_RM; DiffYield) { }
                column(MaterialWeight; MaterialWeight) { }
                column(SeasoningWeight; SeasoningWeight) { }
                column(ProductWeight; ProductWeight) { }
                column(Pack; Pack) { }

                trigger OnAfterGetRecord()
                var
                    LItem: Record Item;
                begin


                    Litem.Reset();
                    Litem.SetFilter("No.", '%1', "Posted Assembly Line"."No.");
                    if Litem.FindFirst() then begin
                        SettingYield := Litem."NXT Setting Yield(%)";
                    end;

                    YieldItem := ("Posted Assembly Header".Quantity / "Posted Assembly Line".Quantity) * 100;
                    DiffYield := YieldItem - SettingYield;

                    DiffYield := YieldItem - SettingYield;

                    case "Posted Assembly Line"."NXT Production Type" of
                        "Posted Assembly Line"."NXT Production Type"::"Pork Cha-Shu":
                            begin
                                if "Posted Assembly Line"."NXT Pork RM Meat" then
                                    MaterialWeight := "Posted Assembly Line"."NXT Pork Weight After Cut/Trim"
                                else
                                    SeasoningWeight := "Posted Assembly Line"."NXT Material Weight(Kg)";

                                ProductWeight := "Posted Assembly Header"."NXT Pork Finish Goods After Packing(Kg)";
                                Pack := "Posted Assembly Header"."NXT Pork Finish Goods After Packing(Pack)";
                            end;
                        "Posted Assembly Line"."NXT Production Type"::"Sauce and Soup":
                            begin
                                MaterialWeight := 0;
                                SeasoningWeight := "Posted Assembly Line"."NXT Material Weight(Kg)";
                                ProductWeight := "Posted Assembly Header"."NXT Soup Finish Goods After Packing(Kg)";
                                Pack := "Posted Assembly Header"."NXT Soup Finish Goods After Packing(Pack)";
                            end;
                        "Posted Assembly Line"."NXT Production Type"::Tumbling:
                            begin
                                if "Posted Assembly Line"."NXT Tumb. Cutting Wt." <> 0 then
                                    MaterialWeight := "Posted Assembly Line"."NXT Material Weight(Kg)"
                                else
                                    SeasoningWeight := "Posted Assembly Line"."NXT Material Weight(Kg)";

                                ProductWeight := "Posted Assembly Header"."NXT Tumb. Finish Goods After Packing(Kg)";
                                Pack := "Posted Assembly Header"."NXT Tumb. Finish Goods After Packing(Pack)";
                            end;
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);

            end;
        }
    }

    trigger OnPreReport()
    var
        myInt: Integer;
    begin
        ShowReportFilter := "Posted Assembly Header".GETFILTERS;

        _USERID := UserId;
        _USERID := FunctionCenterII."BWK GetName"(_USERID);

    end;

    var
        FunctionCenter: Codeunit "BWK Function Center";
        FunctionCenterII: Codeunit "BWK Function Center II";
        ComInfo_Text: Array[10] of Text[250];
        ShowReportFilter: Text[200];
        _USERID: Text[50];
        GDecUnitCost_Out: Decimal; //Unit Cost Item Ledger Entry
        GDecUnitCost_Consump: Decimal; //Unit Cost Item Ledger Entry
        ProductCostperUnit: Decimal;
        fixcostfortiprooteperUnit: Decimal;
        FixCosttiprooteTotal: Decimal;
        CostforTongueBodyTotal: Decimal;
        CostforTongueBodyperUnit: Decimal;

        Spec: Decimal;
        SettingYield: Decimal;
        DiffYield: Decimal;
        CostAfterProcessing: Decimal;
        CostXProductWeight: Decimal;
        YieldItem: Decimal;
        MaterialWeight: Decimal;
        SeasoningWeight: Decimal;
        ProductWeight: Decimal;
        Pack: Decimal;
}
//Customize BW.WW LEK Wannarat 21-10-2024 