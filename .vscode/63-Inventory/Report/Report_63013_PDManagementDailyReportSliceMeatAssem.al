//Customize BW.WW LEK Wannarat 21-10-2024 
report 63013 "NXT PD Management-Assembly"
{
    Caption = 'NXT Assembly-PD Management Daily Report_Slice Meat';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63013_AssemblyPDManDailyReportSliceMeat.rdl';

    dataset
    {
        dataitem("Posted Assembly Header"; "Posted Assembly Header")
        {
            RequestFilterFields = "No.";
            DataItemTableView = where(Reversed = filter(false));
            column(No_FG; "No.") { }
            column(Item_No_FG; "Item No.") { }
            column(Description_FG; Description) { }
            column(Posting_Date_FG; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>')) { }
            column(ComInfo_Text_1; ComInfo_Text[1]) { }
            column(USERID; _USERID) { }
            column(ShowReportFilter; ShowReportFilter) { }
            column(NXT_Cost_Unit; UnitCost) { }
            column(NXT_Total_Material_Cost; TotalCost) { }
            column(CostXProducedWeight; "NXT Material Cost(B/kg)") { }
            column(Quantity_RM; Abs(Quantity)) { }
            column(YieldItem_RM; YieldItem) { }
            column(SettingYield_RM; SettingYield) { }
            column(DiffYield_RM; DiffYield) { }
            column(MaterialWeight; MaterialWeight) { }
            column(SeasoningWeight; SeasoningWeight) { }
            column(ProductWeight; ProductWeight) { }
            column(Pack; Pack) { }
            column(Item_No_RM; ItemNoRM) { }
            column(Description_RM; DescriptionRM) { }

            trigger OnAfterGetRecord()
            var
                LDocNo: Text;
                countComment: Integer;
                lrecAssemblyLines: Record "Posted Assembly Line";
                LItem: Record Item;
                lrecItemLedg: Record "Item Ledger Entry";
            begin
                FunctionCenter."BWK CompanyInformation"(ComInfo_Text, false);
                Clear(MaterialWeight);
                Clear(SeasoningWeight);
                Clear(UnitCost);
                Clear(TotalCost);
                Clear(ItemNoRM);
                Clear(DescriptionRM);
                Clear(YieldItem);

                lrecItemLedg.Reset();
                lrecItemLedg.SetRange("Entry Type", lrecItemLedg."Entry Type"::"Assembly Output");
                lrecItemLedg.SetRange("Document No.", "Posted Assembly Header"."No.");
                if lrecItemLedg.FindFirst() then begin
                    repeat
                        lrecItemLedg.CalcFields("Cost Amount (Actual)");
                        // TotalWeight += lrecItemLedg.GetUnitCostLCY();
                        TotalCost += lrecItemLedg."Cost Amount (Actual)";
                    until lrecItemLedg.Next = 0;
                end;

                PostedAssemblyLines.Reset();
                PostedAssemblyLines.SetRange("Document No.", "No.");
                PostedAssemblyLines.SetRange("Order No.", "Order No.");
                if PostedAssemblyLines.FindFirst() then begin
                    repeat
                        Litem.Reset();
                        Litem.SetFilter("No.", '%1', PostedAssemblyLines."No.");
                        if Litem.FindFirst() then begin
                            SettingYield := Litem."NXT Setting Yield(%)";
                        end;


                        case PostedAssemblyLines."NXT Production Type" of
                            PostedAssemblyLines."NXT Production Type"::Assembly:
                                begin
                                    if PostedAssemblyLines."NXT Pork Cutting Yield(%)" > 0 then begin
                                        MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                        ItemNoRM := PostedAssemblyLines."No.";
                                        DescriptionRM := PostedAssemblyLines.Description;
                                    end
                                    else begin
                                        if not LItem.Get(PostedAssemblyLines."No.") then
                                            LItem.Init();

                                        case LItem."Gen. Prod. Posting Group" of
                                            'FG-001':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            'FG-002':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            else begin
                                                SeasoningWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                            end;
                                        end;
                                    end;

                                    ProductWeight := MaterialWeight;
                                    Pack := "Posted Assembly Header".Quantity;
                                end;
                            PostedAssemblyLines."NXT Production Type"::"Pork Cha-Shu":
                                begin
                                    if PostedAssemblyLines."NXT Pork RM Meat" then begin
                                        MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                        ItemNoRM := PostedAssemblyLines."No.";
                                        DescriptionRM := PostedAssemblyLines.Description;
                                    end
                                    else begin
                                        if not LItem.Get(PostedAssemblyLines."No.") then
                                            LItem.Init();

                                        case LItem."Gen. Prod. Posting Group" of
                                            'FG-001':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    // MaterialWeight += PostedAssemblyLines."NXT Pork Weight After Cut/Trim";
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            'FG-002':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    // MaterialWeight += PostedAssemblyLines."NXT Pork Weight After Cut/Trim";
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            else begin
                                                SeasoningWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                            end;
                                        end;
                                    end;
                                    ProductWeight := "Posted Assembly Header"."NXT Pork Finish Goods After Packing(Kg)";
                                    Pack := "Posted Assembly Header"."NXT Pork Finish Goods After Packing(Pack)";
                                end;
                            PostedAssemblyLines."NXT Production Type"::"Sauce and Soup":
                                begin
                                    MaterialWeight := 0;
                                    SeasoningWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                    ProductWeight := "Posted Assembly Header"."NXT Soup Finish Goods After Packing(Kg)";
                                    Pack := "Posted Assembly Header"."NXT Soup Finish Goods After Packing(Pack)";
                                end;
                            PostedAssemblyLines."NXT Production Type"::Tumbling:
                                begin
                                    if PostedAssemblyLines."NXT Tumb. Cutting Wt." <> 0 then begin
                                        MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                        ItemNoRM := PostedAssemblyLines."No.";
                                        DescriptionRM := PostedAssemblyLines.Description;
                                    end
                                    else begin
                                        if not LItem.Get(PostedAssemblyLines."No.") then
                                            LItem.Init();

                                        case LItem."Gen. Prod. Posting Group" of
                                            'FG-001':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            'FG-002':
                                                begin
                                                    ItemNoRM := LItem."No.";
                                                    DescriptionRM := LItem.Description;
                                                    MaterialWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                                end;
                                            else begin
                                                SeasoningWeight += PostedAssemblyLines."NXT Material Weight(Kg)";
                                            end;
                                        end;
                                    end;

                                    ProductWeight := "Posted Assembly Header"."NXT Tumb. Finish Goods After Packing(Kg)";
                                    Pack := "Posted Assembly Header"."NXT Tumb. Finish Goods After Packing(Pack)";
                                end;
                        end;
                    until PostedAssemblyLines.Next = 0;
                    if PostedAssemblyLines."NXT Production Type" <> PostedAssemblyLines."NXT Production Type"::Assembly then begin
                        if PostedAssemblyLines.Quantity <> 0 then
                            YieldItem := (ProductWeight / (MaterialWeight + SeasoningWeight)) * 100
                    end;
                    DiffYield := YieldItem - SettingYield;
                    if ProductWeight <> 0 then
                        UnitCost := TotalCost / ProductWeight;
                end;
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
        UnitCost: Decimal;
        TotalCost: Decimal;
        PostedAssemblyLines: Record "Posted Assembly Line";
        ItemNoRM: Code[20];
        DescriptionRM: Text;
}
//Customize BW.WW LEK Wannarat 21-10-2024 