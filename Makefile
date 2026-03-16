.PHONY: demo demo-opencode demo-gemini

demo: demo-opencode demo-gemini

demo-opencode:
	rm -f demo/opencode_report_v_0_0_1.html
	ruby convert.rb --input demo/opencode_session.json --output demo/opencode_report_v_0_0_1.html --provider opencode
	@echo "OpenCode Demo report generated: demo/opencode_report_v_0_0_1.html"

demo-gemini:
	rm -f demo/gemini_report_v_0_0_1.html
	ruby convert.rb --input demo/gemini_session.json --output demo/gemini_report_v_0_0_1.html --provider gemini
	@echo "Gemini Demo report generated: demo/gemini_report_v_0_0_1.html"

