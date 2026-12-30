alter table private.ai_limits alter column max_output_tokens set default 8000;
update private.ai_limits set max_output_tokens = 8000 where max_output_tokens = 4000;
