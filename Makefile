.PHONY: with-build build-ext up clean

build-ext:
	docker-compose -f docker-compose.ext.yml build
	docker-compose -f docker-compose.ext.yml run --rm php-ext-builder

up:
	docker-compose up --build --remove-orphans --force-recreate

with-build: build-ext up

clean:
	rm -rf build
	docker-compose -f docker-compose.ext.yml down --rmi local --volumes --remove-orphans
	docker-compose down --rmi local --volumes --remove-orphans
