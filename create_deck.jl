function main(path_to_text)
    # take the text spliting on = and remove ▶
    file = open(path_to_text, "r")
    lines = readlines(file)
    cards = Vector{Tuple{String, String}}()
    for line in lines 
        line = replace(line, "▶" => "")
        line = strip(line)
        parts = split(line, "=")
        if length(parts) == 2
            question = strip(parts[1])
            answer = strip(parts[2])
            push!(cards, (question, answer))
        else
            println("Skipping line: $line")
        end
    end 

    println("cards:")
    display(cards)

    # open the template file loop over it and create an actual deck 
    template_file = open("template.xml", "r")
    template_content = readlines(template_file)
    close(template_file)

    name_of_deck_path = split(path_to_text, "/")[end]
    name_of_deck_path = split(name_of_deck_path, ".")[1]

    new_doc = open("$name_of_deck_path.xml", "w")

    card_template_file = open("card_template.xml", "r")
    card_template_content = readlines(card_template_file)
    close(card_template_file)
    for template_line in template_content
        template_line = replace(template_line, "▶" => "")
        template_line = strip(template_line)
        if contains("___CARDS___", template_line)
            for (question, answer) in cards
                for card_template_line in card_template_content
                    if contains(card_template_line, "Text")
                        card_template_line = replace(card_template_line, "___TEXT___" => question)
                    elseif contains(card_template_line, "speach")
                        split_question = split(question, ",")
                        card_template_line = replace(card_template_line, "__SPEACH___" => split_question[1])
                    elseif contains(card_template_line, "Translation")
                        card_template_line = replace(card_template_line, "___Translation___" => answer)
                    end
                    write(new_doc, card_template_line * "\n")
                end
            end
        elseif contains(template_line, "DECK_NAME")
            template_line = replace(template_line, "___DECK_NAME___" => name_of_deck_path)
            write(new_doc, template_line * "\n")
        else
            write(new_doc, template_line * "\n")
        end

    end

    close(new_doc)
    println("Deck created successfully: $name_of_deck_path.xml")


end

main(ARGS[1])

