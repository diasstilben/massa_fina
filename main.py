import pygame 
from pygame.locals import *
from sys import exit #Função para fechar a janela 


pygame.init()

largura = 640
altura = 480
x = 0
y = 0 

velocidade = 3

tela = pygame.display.set_mode((largura,altura))

pygame.display.set_caption('Jogo')

relogio = pygame.time.Clock()

while True: #Loop principal do jogo

    relogio.tick(100)
    tela.fill((0,0,0))
    for event in pygame.event.get():
        if event.type == QUIT:
            pygame.quit()
            exit()
    teclas = pygame.key.get_pressed()
    if teclas[K_a]:
        x -= velocidade 
    if teclas[K_d]:
        x += velocidade
    if teclas[K_w]:  
        y -= velocidade 
    if teclas[K_s]:
        y += velocidade

    pygame.draw.rect(tela,(255,0,0), (x,y,40,50))

    pygame.display.update()
